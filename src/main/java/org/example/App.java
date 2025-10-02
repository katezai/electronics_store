package org.example;

import java.sql.*;
import java.util.Properties;
import java.io.InputStream;
import java.io.IOException;
import java.math.BigDecimal;

public class App {
    private Connection connection;

    public static void main(String[] args) {
        App app = new App();
        try {
            app.run();
        } catch (Exception e) {
            System.err.println("Ошибка при работе приложения: " + e.getMessage());
            e.printStackTrace();
        }
    }

    public void run() {
        try {
            // Загрузка конфигурации
            Properties props = loadProperties();
            System.out.println("✅ Конфигурация загружена");

            // Подключение к базе данных
            connectToDatabase(props);

            // Запуск миграций Flyway
            runFlywayMigrations(props);

            // Демонстрация CRUD-операций
            demonstrateCRUDOperations();

        } catch (SQLException | IOException e) {
            System.err.println("Ошибка: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeConnection();
        }
    }

    private Properties loadProperties() throws IOException {
        Properties props = new Properties();

        try (InputStream input = getClass().getClassLoader().getResourceAsStream("application.properties")) {
            if (input != null) {
                props.load(input);
            } else {
                throw new IOException("Файл application.properties не найден в classpath");
            }
        }

        String url = props.getProperty("database.url");
        String user = props.getProperty("database.username");
        String password = props.getProperty("database.password");

        // Проверяем обязательные параметры
        if (url == null || user == null || password == null) {
            throw new IOException("Не все обязательные параметры подключения указаны в application.properties");
        }

        // Выводим только безопасную информацию
        System.out.println("✅ Конфигурация application.properties загружена");
        System.out.println("Подключаемся к: " + url);
        System.out.println("Пользователь: " + user);
        System.out.println("Пароль: " + "*".repeat(Math.min(password.length(), 6)));

        return props;
    }

    private void connectToDatabase(Properties props) throws SQLException {
        String url = props.getProperty("database.url");
        String user = props.getProperty("database.username");
        String password = props.getProperty("database.password");

        if (url == null || user == null) {
            throw new SQLException("Не удалось загрузить параметры подключения из application.properties");
        }

        System.out.println("Подключаемся к: " + url);
        System.out.println("Пользователь: " + user);

        try {
            connection = DriverManager.getConnection(url, user, password);
            connection.setAutoCommit(false);
            System.out.println("✅ Успешное подключение к базе данных");
        } catch (SQLException e) {
            System.err.println("❌ Ошибка подключения к базе данных: " + e.getMessage());
            System.err.println("Проверьте:");
            System.err.println("1. Запущен ли PostgreSQL");
            System.err.println("2. Правильность URL: " + url);
            System.err.println("3. Правильность имени пользователя и пароля");
            throw e;
        }
    }

    private void runFlywayMigrations(Properties props) {
        try {
            String url = props.getProperty("flyway.url", props.getProperty("database.url"));
            String user = props.getProperty("flyway.user", props.getProperty("database.username"));
            String password = props.getProperty("flyway.password", props.getProperty("database.password"));

            org.flywaydb.core.Flyway flyway = org.flywaydb.core.Flyway.configure()
                    .dataSource(url, user, password)
                    .locations("classpath:db/migration")
                    .load();

            flyway.migrate();
            System.out.println("✅ Миграции Flyway успешно выполнены");
        } catch (Exception e) {
            System.err.println("❌ Ошибка при выполнении миграций: " + e.getMessage());
            // Не прерываем выполнение, т.к. миграции опциональны
        }
    }

    private void demonstrateCRUDOperations() {
        try {
            System.out.println("\n=== ДЕМОНСТРАЦИЯ CRUD-ОПЕРАЦИЙ ===");

            // 1. Вставка нового товара и покупателя
            System.out.println("\n1. ВСТАВКА НОВЫХ ДАННЫХ:");
            int newProductId = insertNewProduct();
            int newCustomerId = insertNewCustomer();

            // 2. Создание заказа для покупателя
            System.out.println("\n2. СОЗДАНИЕ ЗАКАЗА:");
            createOrderForCustomer(newCustomerId, newProductId);

            // 3. Чтение последних 5 заказов
            System.out.println("\n3. ЧТЕНИЕ ПОСЛЕДНИХ ЗАКАЗОВ:");
            readLastFiveOrders();

            // 4. Обновление цены товара и количества
            System.out.println("\n4. ОБНОВЛЕНИЕ ДАННЫХ:");
            updateProductPriceAndQuantity(newProductId);

            // 5. Удаление тестовых записей
            System.out.println("\n5. УДАЛЕНИЕ ТЕСТОВЫХ ДАННЫХ:");
            deleteTestRecords(newProductId, newCustomerId);

            // Коммит транзакции
            connection.commit();
            System.out.println("\n✅ Все операции успешно выполнены, транзакция завершена");

        } catch (SQLException e) {
            try {
                if (connection != null) {
                    connection.rollback();
                    System.err.println("\n❌ Ошибка в транзакции, выполнен rollback: " + e.getMessage());
                }
            } catch (SQLException rollbackEx) {
                System.err.println("❌ Ошибка при rollback: " + rollbackEx.getMessage());
            }
        }
    }

    private int insertNewProduct() throws SQLException {
        String sql = "INSERT INTO product (description, price, quantity, category) VALUES (?, ?, ?, ?) RETURNING id";

        try (PreparedStatement pstmt = connection.prepareStatement(sql)) {
            pstmt.setString(1, "Тестовый товар - Монитор Dell 27\"");
            pstmt.setBigDecimal(2, new BigDecimal("29999.99"));
            pstmt.setInt(3, 25);
            pstmt.setString(4, "Электроника");

            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                int productId = rs.getInt(1);
                System.out.println("   ✅ Создан новый товар с ID: " + productId);
                return productId;
            }
        }
        throw new SQLException("Не удалось создать новый товар");
    }

    private int insertNewCustomer() throws SQLException {
        String sql = "INSERT INTO customer (first_name, last_name, phone, email) VALUES (?, ?, ?, ?) RETURNING id";

        try (PreparedStatement pstmt = connection.prepareStatement(sql)) {
            pstmt.setString(1, "Тестовый");
            pstmt.setString(2, "Пользователь");
            pstmt.setString(3, "+79160000000");
            pstmt.setString(4, "test.user" + System.currentTimeMillis() + "@example.com");

            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                int customerId = rs.getInt(1);
                System.out.println("   ✅ Создан новый клиент с ID: " + customerId);
                return customerId;
            }
        }
        throw new SQLException("Не удалось создать нового клиента");
    }

    private void createOrderForCustomer(int customerId, int productId) throws SQLException {
        // Сначала получим цену товара
        String priceSql = "SELECT price FROM product WHERE id = ?";
        BigDecimal price = BigDecimal.ZERO;

        try (PreparedStatement pstmt = connection.prepareStatement(priceSql)) {
            pstmt.setInt(1, productId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                price = rs.getBigDecimal("price");
            }
        }

        // Создаем заказ
        String sql = "INSERT INTO orders (product_id, customer_id, quantity, status_id, total_amount) " +
                "VALUES (?, ?, ?, (SELECT id FROM order_status WHERE status_name = 'Новый'), ?)";

        try (PreparedStatement pstmt = connection.prepareStatement(sql)) {
            int quantity = 2;
            BigDecimal totalAmount = price.multiply(new BigDecimal(quantity));

            pstmt.setInt(1, productId);
            pstmt.setInt(2, customerId);
            pstmt.setInt(3, quantity);
            pstmt.setBigDecimal(4, totalAmount);

            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                System.out.println("   ✅ Создан новый заказ для клиента ID: " + customerId);
                System.out.println("   📦 Товар ID: " + productId + ", Количество: " + quantity + ", Сумма: " + totalAmount);
            }
        }
    }

    private void readLastFiveOrders() throws SQLException {
        String sql = "SELECT o.id, o.order_date, c.first_name, c.last_name, " +
                "p.description, o.quantity, o.total_amount, os.status_name " +
                "FROM orders o " +
                "JOIN customer c ON o.customer_id = c.id " +
                "JOIN product p ON o.product_id = p.id " +
                "JOIN order_status os ON o.status_id = os.id " +
                "ORDER BY o.order_date DESC LIMIT 5";

        System.out.println("   📋 Последние 5 заказов:");
        System.out.println("   ┌─────┬─────────────────────┬──────────────────┬────────────────────────────┬─────────┬────────────┬────────────┐");
        System.out.println("   │ ID  │ Дата                │ Клиент           │ Товар                       │ Кол-во  │ Сумма      │ Статус     │");
        System.out.println("   ├─────┼─────────────────────┼──────────────────┼────────────────────────────┼─────────┼────────────┼────────────┤");

        try (Statement stmt = connection.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            while (rs.next()) {
                String description = rs.getString("description");
                if (description.length() > 25) {
                    description = description.substring(0, 22) + "...";
                }

                String customerName = rs.getString("first_name") + " " +
                        rs.getString("last_name").substring(0, 1) + ".";

                System.out.printf("   │ %-3d │ %-19s │ %-16s │ %-26s │ %-7d │ %-10.2f │ %-10s │%n",
                        rs.getInt("id"),
                        rs.getTimestamp("order_date").toString().substring(0, 19),
                        customerName,
                        description,
                        rs.getInt("quantity"),
                        rs.getBigDecimal("total_amount"),
                        rs.getString("status_name"));
            }
        }
        System.out.println("   └─────┴─────────────────────┴──────────────────┴────────────────────────────┴─────────┴────────────┴────────────┘");
    }

    private void updateProductPriceAndQuantity(int productId) throws SQLException {
        // Обновление цены
        String updatePriceSql = "UPDATE product SET price = ? WHERE id = ?";
        try (PreparedStatement pstmt = connection.prepareStatement(updatePriceSql)) {
            pstmt.setBigDecimal(1, new BigDecimal("31999.99"));
            pstmt.setInt(2, productId);

            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                System.out.println("   ✅ Обновлена цена товара с ID: " + productId);
            }
        }

        // Обновление количества
        String updateQuantitySql = "UPDATE product SET quantity = ? WHERE id = ?";
        try (PreparedStatement pstmt = connection.prepareStatement(updateQuantitySql)) {
            pstmt.setInt(1, 20);
            pstmt.setInt(2, productId);

            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                System.out.println("   ✅ Обновлено количество товара с ID: " + productId);
            }
        }
    }

    private void deleteTestRecords(int productId, int customerId) throws SQLException {
        // Сначала удаляем связанные заказы
        String deleteOrdersSql = "DELETE FROM orders WHERE customer_id = ? OR product_id = ?";
        try (PreparedStatement pstmt = connection.prepareStatement(deleteOrdersSql)) {
            pstmt.setInt(1, customerId);
            pstmt.setInt(2, productId);
            int ordersDeleted = pstmt.executeUpdate();
            System.out.println("   ✅ Удалено заказов: " + ordersDeleted);
        }

        // Затем удаляем клиента
        String deleteCustomerSql = "DELETE FROM customer WHERE id = ?";
        try (PreparedStatement pstmt = connection.prepareStatement(deleteCustomerSql)) {
            pstmt.setInt(1, customerId);
            int customersDeleted = pstmt.executeUpdate();
            System.out.println("   ✅ Удалено клиентов: " + customersDeleted);
        }

        // И удаляем товар
        String deleteProductSql = "DELETE FROM product WHERE id = ?";
        try (PreparedStatement pstmt = connection.prepareStatement(deleteProductSql)) {
            pstmt.setInt(1, productId);
            int productsDeleted = pstmt.executeUpdate();
            System.out.println("   ✅ Удалено товаров: " + productsDeleted);
        }
    }

    private void closeConnection() {
        if (connection != null) {
            try {
                connection.close();
                System.out.println("\n✅ Подключение к базе данных закрыто");
            } catch (SQLException e) {
                System.err.println("❌ Ошибка при закрытии подключения: " + e.getMessage());
            }
        }
    }
}
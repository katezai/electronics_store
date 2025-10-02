package org.example;

import java.sql.*;

public class TestConnection {
    public static void main(String[] args) {
        System.out.println("=== Тест подключения на порту 5433 ===");

        String url = "jdbc:postgresql://localhost:5433/order_management";
        String user = "postgres";
        String password = "123";

        try (Connection conn = DriverManager.getConnection(url, user, password)) {
            System.out.println("✅ УСПЕХ! Подключение на порту 5433 установлено!");

            // Проверяем таблицы
            DatabaseMetaData meta = conn.getMetaData();
            ResultSet tables = meta.getTables(null, null, "%", new String[]{"TABLE"});

            System.out.println("Таблицы в базе:");
            while (tables.next()) {
                System.out.println(" - " + tables.getString("TABLE_NAME"));
            }

        } catch (Exception e) {
            System.out.println("❌ Ошибка: " + e.getMessage());
        }
    }
}
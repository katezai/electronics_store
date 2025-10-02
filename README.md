# 🛍️ Система управления заказами для интернет-магазина

## 📋 О проекте

Java-приложение для управления заказами в интернет-магазине электроники с использованием PostgreSQL. Проект реализует полный цикл работы с заказами: от создания товаров и клиентов до обработки заказов и аналитики.

## 🎯 Цели проекта

- Разработка и развертывание приложения для учёта заказов на PostgreSQL
- Создание полнофункциональной схемы базы данных
- Реализация CRUD-операций через JDBC
- Демонстрация работы с транзакциями и миграциями

## 🏗️ Архитектура проекта

### Схема базы данных

```sql
order_status (справочник статусов)
    │
product (товары) ← orders (заказы) → customer (клиенты)
```

### Таблицы БД

- **`order_status`** - справочник статусов заказов (12 статусов)
- **`product`** - каталог товаров с ценами и остатками
- **`customer`** - база клиентов магазина
- **`orders`** - таблица заказов с связями на товары и клиентов

## 🚀 Быстрый старт

### Предварительные требования

- Java 17+
- PostgreSQL 12+
- Maven 3.6+

### Установка и запуск

1. **Клонирование репозитория**
```bash
git clone <repository-url>
cd electronics-store
```

2. **Настройка базы данных**
```sql
CREATE DATABASE order_management;
```

3. **Настройка подключения**
   Отредактируйте `src/main/resources/application.properties`:
```properties
database.url=jdbc:postgresql://localhost:5433/order_management
database.username=your_username
database.password=your_password
```

4. **Запуск приложения**
```bash
mvn clean compile
mvn exec:java -Dexec.mainClass="com.ordersystem.App"
```

## 📁 Структура проекта

```
electronics-store/
├── src/
│   └── main/
│       ├── java/
│       │   └── org/
│       │       └── example/
│       │           └── App.java
│       └── resources/
│           ├── application.properties
│           └── db/
│               └── migration/
│                   └── V1__Initial_schema.sql
├── schema.sql
├── test-queries.sql
└── pom.xml
└── README.md
```

## 🛠️ Функциональность

### CRUD-операции

1. **✅ Создание** - новые товары, клиенты и заказы
2. **✅ Чтение** - сложные JOIN-запросы с агрегацией
3. **✅ Обновление** - цены, остатки, статусы заказов
4. **✅ Удаление** - тестовых данных и архивных записей

### Ключевые возможности

- **Транзакционность** - полный контроль commit/rollback
- **Миграции Flyway** - автоматическое обновление схемы БД
- **PreparedStatement** - защита от SQL-инъекций
- **Аналитика** - топ товаров, статистика продаж
- **Валидация** - проверки целостности данных

## 📊 Примеры запросов

### Топ-5 товаров по продажам
```sql
SELECT
    p.id,
    p.description,
    p.category,
    SUM(o.quantity) AS total_sold,
    SUM(o.total_amount) AS total_revenue
FROM product p
         JOIN orders o ON p.id = o.product_id
WHERE o.status_id IN (6, 7, 8) -- Доставленные/выполненные заказы
GROUP BY p.id, p.description, p.category
ORDER BY total_sold DESC
    LIMIT 5;
```

### Ежемесячная статистика
```sql
SELECT
    DATE_TRUNC('month', o.order_date) AS month,
    p.category,
    COUNT(o.id) AS order_count,
    SUM(o.quantity) AS total_quantity,
    SUM(o.total_amount) AS total_revenue
FROM orders o
    JOIN product p ON o.product_id = p.id
WHERE o.status_id IN (6, 7, 8) -- Успешные заказы
GROUP BY DATE_TRUNC('month', o.order_date), p.category
ORDER BY month DESC, total_revenue DESC;
```

## 🔧 Технологии

- **Java 17** - основной язык разработки
- **PostgreSQL** - система управления базами данных
- **JDBC** - подключение к БД
- **Maven** - управление зависимостями
- **Flyway** - миграции базы данных

## 📈 Особенности реализации

### Безопасность
- Подготовленные statements для всех операций
- Валидация входных данных на уровне БД
- Маскировка чувствительных данных в логах

### Производительность
- Индексы на внешних ключах и часто используемых полях
- Эффективные JOIN-запросы
- Пакетная обработка при необходимости

### Надежность
- Полное управление транзакциями
- Обработка ошибок с rollback
- Автоматическое восстановление при сбоях

## 🗂️ Файлы проекта

- **`schema.sql`** - DDL и тестовые данные
- **`test-queries.sql`** - 10+ запросов для тестирования
- **`App.java`** - основное Java-приложение
- **`application.properties`** - конфигурация подключения

## 🎮 Использование

После запуска приложение демонстрирует:

1. Автоматическое создание схемы БД
2. Наполнение тестовыми данными
3. Выполнение CRUD-операций:
    - Добавление товара и клиента
    - Создание заказа
    - Чтение последних заказов
    - Обновление данных
    - Удаление тестовых записей
4. Откат транзакции при ошибках

## 👥 Разработка

Для внесения изменений:

1. Создайте feature-ветку
2. Реализуйте изменения
3. Протестируйте работу
4. Создайте merge request

---

**Готово к использованию в production-среде!** 🚀
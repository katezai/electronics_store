-- Создание базы данных для учёта заказов
CREATE DATABASE order_management;
\c order_management;

-- Таблица статусов заказов (справочник)
CREATE TABLE IF NOT EXISTS order_status (
                                            id SERIAL PRIMARY KEY,
                                            status_name VARCHAR(50) NOT NULL UNIQUE
);

COMMENT ON TABLE order_status IS 'Справочник статусов заказа';
COMMENT ON COLUMN order_status.id IS 'Уникальный идентификатор статуса';
COMMENT ON COLUMN order_status.status_name IS 'Наименование статуса заказа';

-- Таблица продуктов
CREATE TABLE IF NOT EXISTS product (
                                       id SERIAL PRIMARY KEY,
                                       description TEXT NOT NULL,
                                       price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
                                       quantity INTEGER NOT NULL CHECK (quantity >= 0),
                                       category VARCHAR(100) NOT NULL,
                                       created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE product IS 'Таблица товаров';
COMMENT ON COLUMN product.id IS 'Уникальный идентификатор товара';
COMMENT ON COLUMN product.description IS 'Описание товара';
COMMENT ON COLUMN product.price IS 'Цена товара (должна быть ≥ 0)';
COMMENT ON COLUMN product.quantity IS 'Количество на складе (должно быть ≥ 0)';
COMMENT ON COLUMN product.category IS 'Категория товара';

-- Таблица клиентов
CREATE TABLE IF NOT EXISTS customer (
                                        id SERIAL PRIMARY KEY,
                                        first_name VARCHAR(50) NOT NULL,
                                        last_name VARCHAR(50) NOT NULL,
                                        phone VARCHAR(20),
                                        email VARCHAR(100) NOT NULL UNIQUE,
                                        registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE customer IS 'Таблица клиентов';
COMMENT ON COLUMN customer.id IS 'Уникальный идентификатор клиента';
COMMENT ON COLUMN customer.first_name IS 'Имя клиента';
COMMENT ON COLUMN customer.last_name IS 'Фамилия клиента';
COMMENT ON COLUMN customer.phone IS 'Телефон клиента';
COMMENT ON COLUMN customer.email IS 'Email клиента (уникальный)';

-- Таблица заказов (используем orders вместо order, т.к. order - зарезервированное слово)
CREATE TABLE IF NOT EXISTS orders (
                                      id SERIAL PRIMARY KEY,
                                      product_id INTEGER NOT NULL,
                                      customer_id INTEGER NOT NULL,
                                      order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                      quantity INTEGER NOT NULL CHECK (quantity > 0),
                                      status_id INTEGER NOT NULL,
                                      total_amount DECIMAL(10,2) NOT NULL CHECK (total_amount >= 0)
);

COMMENT ON TABLE orders IS 'Таблица заказов';
COMMENT ON COLUMN orders.id IS 'Уникальный идентификатор заказа';
COMMENT ON COLUMN orders.product_id IS 'Идентификатор товара (внешний ключ)';
COMMENT ON COLUMN orders.customer_id IS 'Идентификатор клиента (внешний ключ)';
COMMENT ON COLUMN orders.order_date IS 'Дата и время заказа';
COMMENT ON COLUMN orders.quantity IS 'Количество товара в заказе (должно быть > 0)';
COMMENT ON COLUMN orders.status_id IS 'Идентификатор статуса заказа (внешний ключ)';
COMMENT ON COLUMN orders.total_amount IS 'Общая сумма заказа';

-- Создание внешних ключей
ALTER TABLE orders
    ADD CONSTRAINT fk_orders_product
        FOREIGN KEY (product_id) REFERENCES product(id);

ALTER TABLE orders
    ADD CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customer(id);

ALTER TABLE orders
    ADD CONSTRAINT fk_orders_status
        FOREIGN KEY (status_id) REFERENCES order_status(id);

-- Создание индексов для улучшения производительности
CREATE INDEX IF NOT EXISTS idx_orders_product_id ON orders(product_id);
CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_status_id ON orders(status_id);
CREATE INDEX IF NOT EXISTS idx_orders_order_date ON orders(order_date);
CREATE INDEX IF NOT EXISTS idx_product_category ON product(category);
CREATE INDEX IF NOT EXISTS idx_customer_email ON customer(email);

-- Заполнение тестовыми данными

-- Статусы заказов (10+ записей)
INSERT INTO order_status (status_name) VALUES
                                           ('Новый'),
                                           ('Подтвержден'),
                                           ('Оплачен'),
                                           ('Собирается'),
                                           ('Готов к отправке'),
                                           ('В пути'),
                                           ('Доставлен'),
                                           ('Выполнен'),
                                           ('Отменен'),
                                           ('Возврат'),
                                           ('Частично возвращен'),
                                           ('Ожидает оплаты')
ON CONFLICT (status_name) DO NOTHING;

-- Продукты (10+ записей)
INSERT INTO product (description, price, quantity, category) VALUES
                                                                 ('Ноутбук Lenovo IdeaPad 3', 45000.00, 15, 'Электроника'),
                                                                 ('Смартфон Xiaomi Redmi Note 12', 25000.00, 30, 'Электроника'),
                                                                 ('Наушники JBL Tune 510BT', 3500.00, 50, 'Аксессуары'),
                                                                 ('Монитор Samsung 24"', 18000.00, 20, 'Электроника'),
                                                                 ('Клавиатура Logitech K120', 1200.00, 40, 'Периферия'),
                                                                 ('Мышь Defender Oscar', 800.00, 60, 'Периферия'),
                                                                 ('Флешка Kingston 64GB', 900.00, 100, 'Накопители'),
                                                                 ('Внешний диск Seagate 1TB', 4000.00, 25, 'Накопители'),
                                                                 ('Роутер TP-Link Archer C54', 3000.00, 35, 'Сетевое оборудование'),
                                                                 ('ИБП Powercom BNT-1000AP', 7000.00, 10, 'Электроника'),
                                                                 ('Коврик для мыши SteelSeries', 1500.00, 80, 'Аксессуары'),
                                                                 ('Веб-камера Logitech C270', 3500.00, 18, 'Периферия')
ON CONFLICT (id) DO NOTHING;

-- Клиенты (10+ записей)
INSERT INTO customer (first_name, last_name, phone, email) VALUES
                                                               ('Иван', 'Иванов', '+79161234567', 'ivan.ivanov@mail.ru'),
                                                               ('Петр', 'Петров', '+79167654321', 'petr.petrov@gmail.com'),
                                                               ('Мария', 'Сидорова', '+79031112233', 'maria.sidorova@yandex.ru'),
                                                               ('Анна', 'Козлова', '+79265554433', 'anna.kozlova@mail.ru'),
                                                               ('Сергей', 'Николаев', '+79183334455', 'sergey.nikolaev@gmail.com'),
                                                               ('Ольга', 'Васильева', '+79058887766', 'olga.vasileva@yandex.ru'),
                                                               ('Дмитрий', 'Павлов', '+79194445566', 'dmitry.pavlov@mail.ru'),
                                                               ('Елена', 'Федорова', '+79207778899', 'elena.fedorova@gmail.com'),
                                                               ('Алексей', 'Морозов', '+79021113344', 'alexey.morozov@yandex.ru'),
                                                               ('Наталья', 'Орлова', '+79150009988', 'natalia.orlova@mail.ru'),
                                                               ('Артем', 'Захаров', '+79213336677', 'artem.zakharov@gmail.com'),
                                                               ('Юлия', 'Титова', '+79044445588', 'yulia.titova@yandex.ru')
ON CONFLICT (id) DO NOTHING;

-- Заказы (10+ записей)
INSERT INTO orders (product_id, customer_id, order_date, quantity, status_id, total_amount) VALUES
                                                                                                (1, 1, '2025-09-15 10:30:00', 1, 7, 45000.00),
                                                                                                (2, 2, '2025-09-16 14:20:00', 2, 6, 50000.00),
                                                                                                (3, 3, '2025-09-17 09:15:00', 1, 8, 3500.00),
                                                                                                (4, 4, '2025-09-18 16:45:00', 1, 5, 18000.00),
                                                                                                (5, 5, '2025-09-19 11:20:00', 3, 4, 3600.00),
                                                                                                (6, 6, '2025-09-20 13:10:00', 2, 3, 1600.00),
                                                                                                (7, 7, '2025-09-21 15:30:00', 5, 2, 4500.00),
                                                                                                (8, 8, '2025-09-22 12:00:00', 1, 1, 4000.00),
                                                                                                (9, 9, '2025-09-23 17:25:00', 2, 7, 6000.00),
                                                                                                (10, 10, '2025-09-24 08:40:00', 1, 6, 7000.00),
                                                                                                (11, 11, '2025-09-25 10:50:00', 4, 5, 6000.00),
                                                                                                (12, 12, '2025-09-26 14:15:00', 1, 4, 3500.00),
                                                                                                (2, 1, '2025-09-27 09:30:00', 1, 3, 25000.00),
                                                                                                (3, 5, '2025-09-28 16:20:00', 2, 2, 7000.00)
ON CONFLICT (id) DO NOTHING;
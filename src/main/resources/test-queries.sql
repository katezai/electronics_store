-- test-queries.sql
-- Запросы для системы учёта заказов

-- =============================================
-- ЗАПРОСЫ НА ЧТЕНИЕ (5 запросов)
-- =============================================

-- 1. Список всех заказов за последние 7 дней с именем покупателя и описанием товара
SELECT
    o.id AS order_id,
    o.order_date,
    c.first_name || ' ' || c.last_name AS customer_name,
    p.description AS product_name,
    o.quantity,
    o.total_amount,
    os.status_name AS status
FROM orders o
         JOIN customer c ON o.customer_id = c.id
         JOIN product p ON o.product_id = p.id
         JOIN order_status os ON o.status_id = os.id
WHERE o.order_date >= CURRENT_DATE - INTERVAL '7 days'
ORDER BY o.order_date DESC;

-- 2. Топ-5 самых популярных товаров (по количеству продаж)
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

-- 3. Клиенты с их общей суммой заказов и количеством заказов
SELECT
    c.id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    COUNT(o.id) AS total_orders,
    COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM customer c
         LEFT JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, customer_name, c.email
ORDER BY total_spent DESC;

-- 4. Ежемесячная статистика продаж по категориям товаров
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

-- 5. Товары с низким остатком на складе (меньше 15 штук)
SELECT
    p.id,
    p.description,
    p.category,
    p.quantity,
    p.price,
    CASE
        WHEN p.quantity < 5 THEN 'КРИТИЧЕСКИ НИЗКИЙ'
        WHEN p.quantity < 15 THEN 'НИЗКИЙ'
        ELSE 'НОРМАЛЬНЫЙ'
        END AS stock_level
FROM product p
WHERE p.quantity < 15
ORDER BY p.quantity ASC;

-- =============================================
-- ЗАПРОСЫ НА ИЗМЕНЕНИЕ (3 запроса)
-- =============================================

-- 6. Обновление количества товара на складе после доставки заказа
UPDATE product
SET quantity = quantity - (
    SELECT COALESCE(SUM(o.quantity), 0)
    FROM orders o
    WHERE o.product_id = product.id
      AND o.status_id = 7 -- Статус "Доставлен"
      AND o.order_date >= CURRENT_DATE - INTERVAL '30 days'
    )
WHERE id IN (
    SELECT DISTINCT product_id
    FROM orders
    WHERE status_id = 7
  AND order_date >= CURRENT_DATE - INTERVAL '30 days'
    );

-- 7. Обновление статуса заказов, которые "В пути" более 3 дней, на "Доставлен"
UPDATE orders
SET status_id = (
    SELECT id FROM order_status WHERE status_name = 'Доставлен'
)
WHERE status_id = (
    SELECT id FROM order_status WHERE status_name = 'В пути'
)
  AND order_date <= CURRENT_DATE - INTERVAL '3 days';

-- 8. Повышение цены на 5% для товаров категории "Электроника" с высокой популярностью
UPDATE product
SET price = price * 1.05
WHERE category = 'Электроника'
  AND id IN (
    SELECT p.id
    FROM product p
             JOIN orders o ON p.id = o.product_id
    GROUP BY p.id
    HAVING SUM(o.quantity) > 10
);

-- =============================================
-- ЗАПРОСЫ НА УДАЛЕНИЕ (2 запроса)
-- =============================================

-- 9. Удаление клиентов без заказов (очистка неактивных пользователей)
DELETE FROM customer
WHERE id NOT IN (
    SELECT DISTINCT customer_id
    FROM orders
    WHERE customer_id IS NOT NULL
)
  AND registration_date < CURRENT_DATE - INTERVAL '6 months';

-- 10. Удаление отмененных заказов старше 1 года (архивация)
DELETE FROM orders
WHERE status_id = (
    SELECT id FROM order_status WHERE status_name = 'Отменен'
)
  AND order_date < CURRENT_DATE - INTERVAL '1 year';

-- =============================================
-- ДОПОЛНИТЕЛЬНЫЕ ЗАПРОСЫ ДЛЯ ПРОВЕРКИ
-- =============================================

-- Проверка количества записей после выполнения операций
SELECT 'Клиенты:' AS table_name, COUNT(*) AS record_count FROM customer
UNION ALL
SELECT 'Товары:', COUNT(*) FROM product
UNION ALL
SELECT 'Заказы:', COUNT(*) FROM orders
UNION ALL
SELECT 'Статусы заказов:', COUNT(*) FROM order_status;
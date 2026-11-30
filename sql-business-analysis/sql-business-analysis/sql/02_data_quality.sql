-- 02 | Data quality checks
-- Each query should return zero rows (except the duplicate check if data is altered).

-- Duplicate primary keys
SELECT customer_id, COUNT(*) FROM customers GROUP BY customer_id HAVING COUNT(*) > 1;
SELECT product_id, COUNT(*) FROM products GROUP BY product_id HAVING COUNT(*) > 1;
SELECT order_id, COUNT(*) FROM orders GROUP BY order_id HAVING COUNT(*) > 1;
SELECT order_item_id, COUNT(*) FROM order_items GROUP BY order_item_id HAVING COUNT(*) > 1;

-- Orders without items
SELECT o.order_id
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.order_id
WHERE oi.order_id IS NULL;

-- Invalid delivery chronology
SELECT order_id, order_date, actual_delivery_date
FROM orders
WHERE actual_delivery_date < order_date;

-- Null or invalid prices / quantities
SELECT * FROM order_items WHERE unit_price < 0 OR quantity <= 0;

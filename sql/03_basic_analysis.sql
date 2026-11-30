-- 03 | Basic business analysis

-- 1. Order volume and status
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status
ORDER BY order_count DESC;

-- 2. Monthly gross revenue from delivered/processing orders
SELECT DATE_TRUNC('month', o.order_date)::date AS sales_month,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS gross_revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status IN ('Delivered', 'Processing')
GROUP BY 1
ORDER BY 1;

-- 3. Revenue by product category
SELECT p.category,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status IN ('Delivered', 'Processing')
GROUP BY p.category
ORDER BY revenue DESC;

-- 4. Average order value (valid commercial orders)
WITH order_revenue AS (
    SELECT o.order_id, SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status IN ('Delivered', 'Processing')
    GROUP BY o.order_id
)
SELECT ROUND(AVG(order_total), 2) AS average_order_value
FROM order_revenue;

-- 5. Revenue by customer segment
SELECT c.customer_segment,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status IN ('Delivered', 'Processing')
GROUP BY c.customer_segment
ORDER BY revenue DESC;

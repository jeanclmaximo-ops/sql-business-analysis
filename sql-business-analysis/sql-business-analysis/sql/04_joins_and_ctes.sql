-- 04 | JOINs and CTEs

-- 1. Customer-level sales summary
SELECT c.customer_id, c.customer_name, c.region,
       COUNT(DISTINCT o.order_id) AS order_count,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status IN ('Delivered', 'Processing')
GROUP BY c.customer_id, c.customer_name, c.region
ORDER BY revenue DESC;

-- 2. Regional revenue and order count
WITH regional_sales AS (
    SELECT c.region, o.order_id,
           SUM(oi.quantity * oi.unit_price) AS order_revenue
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status IN ('Delivered', 'Processing')
    GROUP BY c.region, o.order_id
)
SELECT region, COUNT(*) AS orders,
       ROUND(SUM(order_revenue), 2) AS revenue,
       ROUND(AVG(order_revenue), 2) AS average_order_value
FROM regional_sales
GROUP BY region
ORDER BY revenue DESC;

-- 3. Estimated gross margin by category
SELECT p.category,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue,
       ROUND(SUM(oi.quantity * p.unit_cost), 2) AS estimated_cost,
       ROUND(SUM(oi.quantity * (oi.unit_price - p.unit_cost)), 2) AS estimated_gross_margin
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
JOIN orders o ON o.order_id = oi.order_id
WHERE o.status IN ('Delivered', 'Processing')
GROUP BY p.category
ORDER BY estimated_gross_margin DESC;

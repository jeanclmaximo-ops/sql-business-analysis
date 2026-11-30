-- 05 | Window functions

-- 1. Rank products by revenue within each category
WITH product_revenue AS (
    SELECT p.category, p.product_id, p.product_name,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi ON oi.product_id = p.product_id
    JOIN orders o ON o.order_id = oi.order_id
    WHERE o.status IN ('Delivered', 'Processing')
    GROUP BY p.category, p.product_id, p.product_name
)
SELECT category, product_name, ROUND(revenue, 2) AS revenue,
       DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS category_rank
FROM product_revenue
ORDER BY category, category_rank;

-- 2. Month-over-month revenue change
WITH monthly_revenue AS (
    SELECT DATE_TRUNC('month', o.order_date)::date AS sales_month,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status IN ('Delivered', 'Processing')
    GROUP BY 1
),
with_previous AS (
    SELECT sales_month, revenue,
           LAG(revenue) OVER (ORDER BY sales_month) AS previous_month_revenue
    FROM monthly_revenue
)
SELECT sales_month,
       ROUND(revenue, 2) AS revenue,
       ROUND(previous_month_revenue, 2) AS previous_month_revenue,
       ROUND(100.0 * (revenue - previous_month_revenue) / NULLIF(previous_month_revenue, 0), 2) AS mom_change_pct
FROM with_previous
ORDER BY sales_month;

-- 3. On-time delivery rate (OTD)
SELECT
    COUNT(*) FILTER (WHERE actual_delivery_date <= promised_delivery_date) AS delivered_on_time,
    COUNT(*) AS delivered_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE actual_delivery_date <= promised_delivery_date)
        / NULLIF(COUNT(*), 0), 2
    ) AS otd_pct
FROM orders
WHERE status = 'Delivered'
  AND actual_delivery_date IS NOT NULL
  AND promised_delivery_date IS NOT NULL;

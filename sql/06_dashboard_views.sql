-- 06 | Power BI-ready analytical views
-- Run after schema creation, CSV import and the previous analysis scripts.

CREATE OR REPLACE VIEW vw_monthly_sales AS
WITH order_totals AS (
    SELECT
        o.order_id,
        DATE_TRUNC('month', o.order_date)::date AS sales_month,
        SUM(oi.quantity * oi.unit_price) AS order_revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status IN ('Delivered', 'Processing')
    GROUP BY o.order_id, DATE_TRUNC('month', o.order_date)::date
)
SELECT
    sales_month,
    COUNT(*) AS order_count,
    ROUND(SUM(order_revenue), 2) AS gross_revenue,
    ROUND(AVG(order_revenue), 2) AS average_order_value
FROM order_totals
GROUP BY sales_month;

CREATE OR REPLACE VIEW vw_sales_by_category AS
SELECT
    p.category,
    COUNT(DISTINCT o.order_id) AS order_count,
    SUM(oi.quantity) AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue,
    ROUND(SUM(oi.quantity * p.unit_cost), 2) AS estimated_cost,
    ROUND(SUM(oi.quantity * (oi.unit_price - p.unit_cost)), 2) AS estimated_gross_margin
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
JOIN orders o ON o.order_id = oi.order_id
WHERE o.status IN ('Delivered', 'Processing')
GROUP BY p.category;

CREATE OR REPLACE VIEW vw_sales_by_region AS
WITH order_totals AS (
    SELECT
        c.region,
        o.order_id,
        SUM(oi.quantity * oi.unit_price) AS order_revenue
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status IN ('Delivered', 'Processing')
    GROUP BY c.region, o.order_id
)
SELECT
    region,
    COUNT(*) AS order_count,
    ROUND(SUM(order_revenue), 2) AS revenue,
    ROUND(AVG(order_revenue), 2) AS average_order_value
FROM order_totals
GROUP BY region;

CREATE OR REPLACE VIEW vw_sales_by_customer_segment AS
WITH order_totals AS (
    SELECT
        c.customer_segment,
        o.order_id,
        SUM(oi.quantity * oi.unit_price) AS order_revenue
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status IN ('Delivered', 'Processing')
    GROUP BY c.customer_segment, o.order_id
)
SELECT
    customer_segment,
    COUNT(*) AS order_count,
    ROUND(SUM(order_revenue), 2) AS revenue,
    ROUND(AVG(order_revenue), 2) AS average_order_value
FROM order_totals
GROUP BY customer_segment;

CREATE OR REPLACE VIEW vw_delivery_performance AS
SELECT
    COUNT(*) AS delivered_orders_with_dates,
    COUNT(*) FILTER (WHERE actual_delivery_date <= promised_delivery_date) AS on_time_orders,
    COUNT(*) FILTER (WHERE actual_delivery_date > promised_delivery_date) AS late_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE actual_delivery_date <= promised_delivery_date)
        / NULLIF(COUNT(*), 0),
        2
    ) AS otd_pct
FROM orders
WHERE status = 'Delivered'
  AND actual_delivery_date IS NOT NULL
  AND promised_delivery_date IS NOT NULL;

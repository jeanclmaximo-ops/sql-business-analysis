-- Power BI fact table view | one row per order item
CREATE OR REPLACE VIEW vw_fact_sales AS
SELECT
    oi.order_item_id,
    o.order_id,
    o.order_date,
    DATE_TRUNC('month', o.order_date)::date AS sales_month,
    o.status AS order_status,
    o.promised_delivery_date,
    o.actual_delivery_date,
    CASE
        WHEN o.status = 'Delivered'
         AND o.actual_delivery_date IS NOT NULL
         AND o.promised_delivery_date IS NOT NULL
         AND o.actual_delivery_date <= o.promised_delivery_date
        THEN 1 ELSE 0
    END AS on_time_order_flag,
    c.customer_id,
    c.customer_name,
    c.city,
    c.region,
    c.customer_segment,
    p.product_id,
    p.product_name,
    p.category,
    oi.quantity,
    oi.unit_price,
    p.unit_cost,
    (oi.quantity * oi.unit_price)::numeric(14,2) AS gross_revenue,
    (oi.quantity * p.unit_cost)::numeric(14,2) AS estimated_cost,
    (oi.quantity * (oi.unit_price - p.unit_cost))::numeric(14,2) AS estimated_gross_margin
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN customers c ON c.customer_id = o.customer_id
JOIN products p ON p.product_id = oi.product_id;

-- One row per order, useful for order-count and average-ticket measures.
CREATE OR REPLACE VIEW vw_fact_orders AS
SELECT
    o.order_id,
    o.order_date,
    DATE_TRUNC('month', o.order_date)::date AS sales_month,
    o.status AS order_status,
    o.customer_id,
    c.customer_name,
    c.city,
    c.region,
    c.customer_segment,
    COUNT(oi.order_item_id) AS item_lines,
    COALESCE(SUM(oi.quantity), 0) AS units,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0)::numeric(14,2) AS order_revenue,
    CASE
        WHEN o.status = 'Delivered'
         AND o.actual_delivery_date IS NOT NULL
         AND o.promised_delivery_date IS NOT NULL
         AND o.actual_delivery_date <= o.promised_delivery_date
        THEN 1 ELSE 0
    END AS on_time_order_flag,
    CASE
        WHEN o.status = 'Delivered'
         AND o.actual_delivery_date IS NOT NULL
         AND o.promised_delivery_date IS NOT NULL
        THEN 1 ELSE 0
    END AS eligible_otd_flag
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY
    o.order_id, o.order_date, o.status, o.customer_id,
    c.customer_name, c.city, c.region, c.customer_segment,
    o.actual_delivery_date, o.promised_delivery_date;

-- 02 | Data quality checks
-- The workflow must fail if any critical integrity rule is violated.

DO $$
DECLARE
    issue_count INTEGER;
BEGIN
    -- Orders must have at least one item.
    SELECT COUNT(*) INTO issue_count
    FROM orders o
    WHERE NOT EXISTS (
        SELECT 1 FROM order_items oi WHERE oi.order_id = o.order_id
    );
    IF issue_count > 0 THEN
        RAISE EXCEPTION 'Data quality failure: % orders without items', issue_count;
    END IF;

    -- Delivery cannot happen before the order date.
    SELECT COUNT(*) INTO issue_count
    FROM orders
    WHERE actual_delivery_date < order_date;
    IF issue_count > 0 THEN
        RAISE EXCEPTION 'Data quality failure: % deliveries before order date', issue_count;
    END IF;

    -- Product prices and costs must be present and non-negative.
    SELECT COUNT(*) INTO issue_count
    FROM products
    WHERE unit_price IS NULL OR unit_cost IS NULL
       OR unit_price < 0 OR unit_cost < 0;
    IF issue_count > 0 THEN
        RAISE EXCEPTION 'Data quality failure: % products with invalid price/cost', issue_count;
    END IF;

    -- Order item quantities and transaction prices must be valid.
    SELECT COUNT(*) INTO issue_count
    FROM order_items
    WHERE quantity IS NULL OR quantity <= 0
       OR unit_price IS NULL OR unit_price < 0;
    IF issue_count > 0 THEN
        RAISE EXCEPTION 'Data quality failure: % order items with invalid quantity/price', issue_count;
    END IF;

    -- Every order must reference an existing customer.
    SELECT COUNT(*) INTO issue_count
    FROM orders o
    LEFT JOIN customers c ON c.customer_id = o.customer_id
    WHERE c.customer_id IS NULL;
    IF issue_count > 0 THEN
        RAISE EXCEPTION 'Data quality failure: % orders with unknown customers', issue_count;
    END IF;

    -- Every order item must reference an existing order and product.
    SELECT COUNT(*) INTO issue_count
    FROM order_items oi
    LEFT JOIN orders o ON o.order_id = oi.order_id
    LEFT JOIN products p ON p.product_id = oi.product_id
    WHERE o.order_id IS NULL OR p.product_id IS NULL;
    IF issue_count > 0 THEN
        RAISE EXCEPTION 'Data quality failure: % order items with invalid references', issue_count;
    END IF;
END $$;

-- Compact validation summary for the CI log.
SELECT
    (SELECT COUNT(*) FROM customers) AS customers,
    (SELECT COUNT(*) FROM products) AS products,
    (SELECT COUNT(*) FROM orders) AS orders,
    (SELECT COUNT(*) FROM order_items) AS order_items;

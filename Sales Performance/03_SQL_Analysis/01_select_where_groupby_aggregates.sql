-- ============================================================================
-- STEP 3.1: SELECT, WHERE, GROUP BY, HAVING & Aggregate Functions
-- ============================================================================

-- 1. Overall Sales Aggregates (COUNT, SUM, AVG, MIN, MAX)
SELECT
    COUNT(*)                                    AS line_items,
    COUNT(DISTINCT order_id)                    AS total_orders,
    SUM(quantity)                               AS total_units_sold,
    ROUND(SUM(quantity * unit_price), 2)        AS total_revenue,
    ROUND(AVG(quantity * unit_price), 2)        AS avg_line_revenue,
    MIN(unit_price)                             AS lowest_unit_price,
    MAX(unit_price)                             AS highest_unit_price
FROM order_items;

-- 2. Filter High-Value Line Items (WHERE + ORDER BY)
SELECT
    order_id,
    product_id,
    quantity,
    unit_price,
    (quantity * unit_price) AS line_total
FROM order_items
WHERE quantity >= 2
  AND unit_price >= 500
ORDER BY line_total DESC
LIMIT 25;

-- 3. Monthly Order Volume & Units Sold (GROUP BY + HAVING)
SELECT
    DATE_TRUNC('month', order_ts)::DATE AS sales_month,
    COUNT(*)                            AS total_orders
FROM orders
WHERE order_ts >= '2019-01-01'
GROUP BY DATE_TRUNC('month', order_ts)::DATE
HAVING COUNT(*) > 10000
ORDER BY sales_month;

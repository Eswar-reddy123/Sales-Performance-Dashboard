-- ============================================================================
-- STEP 3.2: INNER JOIN & LEFT JOIN Analysis
-- ============================================================================

-- 1. INNER JOIN: Revenue & Units by Product Category
SELECT
    p.category,
    COUNT(DISTINCT oi.order_id)               AS orders_count,
    SUM(oi.quantity)                          AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM order_items oi
INNER JOIN products p ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;

-- 2. INNER JOIN across 4 tables: City & State Sales Summary
SELECT
    l.city,
    l.state_code,
    COUNT(DISTINCT o.order_id)                AS total_orders,
    SUM(oi.quantity)                          AS total_units,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM orders o
INNER JOIN locations l    ON l.location_id = o.location_id
INNER JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY l.city, l.state_code
ORDER BY total_revenue DESC;

-- 3. LEFT JOIN: Check Which Products Had Zero Sales in Jan 2020
--    (Demonstrates how LEFT JOIN preserves all catalog products even with 0 sales)
SELECT
    p.product_name,
    p.category,
    COALESCE(SUM(oi.quantity), 0)                     AS jan_2020_units,
    COALESCE(ROUND(SUM(oi.quantity * oi.unit_price), 2), 0.00) AS jan_2020_revenue
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
LEFT JOIN orders o
    ON o.order_id = oi.order_id
   AND o.order_ts >= '2020-01-01'
   AND o.order_ts <  '2020-02-01'
WHERE o.order_id IS NOT NULL OR oi.order_id IS NULL
GROUP BY p.product_name, p.category
ORDER BY jan_2020_revenue DESC, p.product_name;

-- 4. Clean LEFT JOIN pattern using a filtered CTE for Jan 2020 orders
WITH jan_2020_items AS (
    SELECT oi.product_id, oi.quantity, oi.unit_price
    FROM order_items oi
    INNER JOIN orders o ON o.order_id = oi.order_id
    WHERE o.order_ts >= '2020-01-01' AND o.order_ts < '2020-02-01'
)
SELECT
    p.product_name,
    p.category,
    COALESCE(SUM(j.quantity), 0)                      AS jan_2020_units,
    COALESCE(ROUND(SUM(j.quantity * j.unit_price), 2), 0.00) AS jan_2020_revenue
FROM products p
LEFT JOIN jan_2020_items j ON j.product_id = p.product_id
GROUP BY p.product_name, p.category
ORDER BY jan_2020_units ASC, p.product_name;

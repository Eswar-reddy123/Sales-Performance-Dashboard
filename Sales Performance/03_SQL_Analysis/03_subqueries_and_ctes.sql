-- ============================================================================
-- STEP 3.3: Subqueries & Common Table Expressions (CTEs)
-- ============================================================================

-- 1. Subquery: Find Orders Whose Total Value Exceeds the Overall Average Order Value
WITH order_totals AS (
    SELECT
        o.order_id,
        o.order_ts,
        l.city,
        l.state_code,
        SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    JOIN locations l    ON l.location_id = o.location_id
    JOIN order_items oi ON oi.order_id = o.order_id
    GROUP BY o.order_id, o.order_ts, l.city, l.state_code
)
SELECT
    order_id,
    order_ts,
    city,
    state_code,
    ROUND(order_total, 2) AS order_total
FROM order_totals
WHERE order_total > (SELECT AVG(order_total) FROM order_totals)
ORDER BY order_total DESC
LIMIT 25;

-- 2. Multi-CTE: Monthly Revenue vs Overall Monthly Average
WITH monthly_rev AS (
    SELECT
        TO_CHAR(o.order_ts, 'YYYY-MM')             AS year_month,
        COUNT(DISTINCT o.order_id)                 AS orders_count,
        ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_ts < '2020-01-01'
    GROUP BY TO_CHAR(o.order_ts, 'YYYY-MM')
),
avg_month AS (
    SELECT ROUND(AVG(revenue), 2) AS avg_monthly_revenue
    FROM monthly_rev
)
SELECT
    m.year_month,
    m.orders_count,
    m.revenue,
    a.avg_monthly_revenue,
    ROUND(m.revenue - a.avg_monthly_revenue, 2) AS variance_from_avg,
    CASE
        WHEN m.revenue >= a.avg_monthly_revenue THEN 'Above Average'
        ELSE 'Below Average'
    END AS performance_tier
FROM monthly_rev m
CROSS JOIN avg_month a
ORDER BY m.year_month;

-- 3. CTE: Top 15 Frequently Bought Together Product Pairs (Market Basket)
WITH multi_item_orders AS (
    SELECT order_id
    FROM order_items
    GROUP BY order_id
    HAVING COUNT(*) > 1
)
SELECT
    p1.product_name AS product_a,
    p2.product_name AS product_b,
    COUNT(*)        AS co_purchase_count
FROM order_items a
JOIN multi_item_orders m ON m.order_id = a.order_id
JOIN order_items b
    ON b.order_id = a.order_id
   AND a.product_id < b.product_id
JOIN products p1 ON p1.product_id = a.product_id
JOIN products p2 ON p2.product_id = b.product_id
GROUP BY p1.product_name, p2.product_name
ORDER BY co_purchase_count DESC
LIMIT 15;

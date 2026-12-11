-- ============================================================================
-- STEP 3.4: Window Functions (ROW_NUMBER, RANK, DENSE_RANK, LAG, LEAD, Running SUM)
-- ============================================================================

-- 1. LAG & LEAD: Month-over-Month (MoM) Revenue Growth %
WITH monthly_sales AS (
    SELECT
        TO_CHAR(o.order_ts, 'YYYY-MM')             AS year_month,
        COUNT(DISTINCT o.order_id)                 AS total_orders,
        ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    GROUP BY TO_CHAR(o.order_ts, 'YYYY-MM')
)
SELECT
    year_month,
    total_orders,
    revenue,
    LAG(revenue)  OVER (ORDER BY year_month) AS prev_month_revenue,
    LEAD(revenue) OVER (ORDER BY year_month) AS next_month_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY year_month))
        / NULLIF(LAG(revenue) OVER (ORDER BY year_month), 0) * 100,
        2
    ) AS mom_growth_pct,
    ROUND(
        SUM(revenue) OVER (ORDER BY year_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW),
        2
    ) AS running_cumulative_revenue
FROM monthly_sales
ORDER BY year_month;

-- 2. RANK & DENSE_RANK: City Performance Ranking + Revenue Share %
SELECT
    l.city,
    l.state_code,
    COUNT(DISTINCT o.order_id)                 AS total_orders,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price) * 100.0
        / SUM(SUM(oi.quantity * oi.unit_price)) OVER (),
        2
    )                                          AS revenue_share_pct,
    RANK()       OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS rev_rank,
    DENSE_RANK() OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS rev_dense_rank
FROM orders o
JOIN locations l    ON l.location_id = o.location_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY l.city, l.state_code
ORDER BY total_revenue DESC;

-- 3. ROW_NUMBER() Partitioned: Top 2 Best-Selling Products per City
WITH city_product_sales AS (
    SELECT
        l.city,
        l.state_code,
        p.product_name,
        SUM(oi.quantity)                           AS units_sold,
        ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue,
        ROW_NUMBER() OVER (
            PARTITION BY l.city, l.state_code
            ORDER BY SUM(oi.quantity * oi.unit_price) DESC
        ) AS rn
    FROM orders o
    JOIN locations l    ON l.location_id = o.location_id
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    GROUP BY l.city, l.state_code, p.product_name
)
SELECT
    city,
    state_code,
    rn AS city_product_rank,
    product_name,
    units_sold,
    revenue
FROM city_product_sales
WHERE rn <= 2
ORDER BY city, state_code, rn;

-- 4. Pareto (80/20) Product Cumulative Revenue Share
WITH prod_rev AS (
    SELECT
        p.product_name,
        p.category,
        SUM(oi.quantity)                           AS units_sold,
        ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
    FROM order_items oi
    JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.product_name, p.category
)
SELECT
    product_name,
    category,
    units_sold,
    revenue,
    ROUND(revenue * 100.0 / SUM(revenue) OVER (), 2) AS rev_pct,
    ROUND(
        SUM(revenue) OVER (
            ORDER BY revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) * 100.0 / SUM(revenue) OVER (),
        2
    ) AS cumulative_rev_pct
FROM prod_rev
ORDER BY revenue DESC;

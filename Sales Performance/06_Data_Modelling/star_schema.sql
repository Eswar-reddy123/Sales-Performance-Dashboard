-- ============================================================================
-- STEP 6: Star Schema Data Model + Indexes + Materialized Views (PostgreSQL)
-- ============================================================================
-- Builds the Kimball Star Schema inside the 'analytics' schema so Power BI
-- or any SQL BI tool connects directly to clean, fast dimension & fact tables.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS analytics;

DROP MATERIALIZED VIEW IF EXISTS analytics.mv_monthly_sales_summary;
DROP MATERIALIZED VIEW IF EXISTS analytics.mv_product_performance;
DROP TABLE IF EXISTS analytics.fact_sales;
DROP TABLE IF EXISTS analytics.dim_date;
DROP TABLE IF EXISTS analytics.dim_product;
DROP TABLE IF EXISTS analytics.dim_location;

-- 1. Dimension: Date
CREATE TABLE analytics.dim_date AS
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INT        AS date_key,
    d::DATE                            AS full_date,
    EXTRACT(YEAR FROM d)::INT          AS year_num,
    EXTRACT(QUARTER FROM d)::INT       AS quarter_num,
    EXTRACT(MONTH FROM d)::INT         AS month_num,
    TO_CHAR(d, 'Mon')                  AS month_short,
    TO_CHAR(d, 'YYYY-MM')              AS year_month,
    EXTRACT(ISODOW FROM d)::INT        AS day_of_week,
    TO_CHAR(d, 'Dy')                   AS day_short,
    (EXTRACT(ISODOW FROM d) IN (6, 7)) AS is_weekend
FROM GENERATE_SERIES(
    (SELECT MIN(order_ts)::DATE FROM orders),
    (SELECT MAX(order_ts)::DATE FROM orders),
    INTERVAL '1 day'
) AS d;

ALTER TABLE analytics.dim_date ADD PRIMARY KEY (date_key);

-- 2. Dimension: Product
CREATE TABLE analytics.dim_product AS
SELECT
    product_id,
    product_name,
    category,
    list_price,
    CASE
        WHEN list_price < 25  THEN 'Budget (<$25)'
        WHEN list_price < 200 THEN 'Mid-Range ($25-$199)'
        WHEN list_price < 700 THEN 'Premium ($200-$699)'
        ELSE 'Flagship ($700+)'
    END AS price_tier
FROM products;

ALTER TABLE analytics.dim_product ADD PRIMARY KEY (product_id);

-- 3. Dimension: Location
CREATE TABLE analytics.dim_location AS
SELECT
    location_id,
    city,
    state_code,
    postal_code,
    CASE state_code
        WHEN 'CA' THEN 'West'
        WHEN 'OR' THEN 'West'
        WHEN 'WA' THEN 'West'
        WHEN 'NY' THEN 'Northeast'
        WHEN 'MA' THEN 'Northeast'
        WHEN 'ME' THEN 'Northeast'
        WHEN 'TX' THEN 'South'
        WHEN 'GA' THEN 'South'
        ELSE 'Other'
    END AS us_region
FROM locations;

ALTER TABLE analytics.dim_location ADD PRIMARY KEY (location_id);

-- 4. Fact: Sales (Line-item grain)
CREATE TABLE analytics.fact_sales AS
SELECT
    oi.order_item_id,
    o.order_id,
    TO_CHAR(o.order_ts, 'YYYYMMDD')::INT  AS date_key,
    EXTRACT(HOUR FROM o.order_ts)::INT    AS order_hour,
    oi.product_id,
    o.location_id,
    oi.quantity,
    oi.unit_price,
    ROUND(oi.quantity * oi.unit_price, 2) AS line_revenue
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id;

ALTER TABLE analytics.fact_sales ADD PRIMARY KEY (order_item_id);
ALTER TABLE analytics.fact_sales
    ADD CONSTRAINT fk_fact_date     FOREIGN KEY (date_key)    REFERENCES analytics.dim_date(date_key),
    ADD CONSTRAINT fk_fact_product  FOREIGN KEY (product_id)  REFERENCES analytics.dim_product(product_id),
    ADD CONSTRAINT fk_fact_location FOREIGN KEY (location_id) REFERENCES analytics.dim_location(location_id);

-- 5. Performance Indexes
CREATE INDEX IF NOT EXISTS idx_fact_sales_date_loc ON analytics.fact_sales (date_key, location_id);
CREATE INDEX IF NOT EXISTS idx_fact_sales_product  ON analytics.fact_sales (product_id);
CREATE INDEX IF NOT EXISTS idx_fact_sales_order_id ON analytics.fact_sales (order_id);
CREATE INDEX IF NOT EXISTS idx_fact_sales_hour     ON analytics.fact_sales (order_hour);

-- 6. Materialized Views + Refresh Procedure
CREATE MATERIALIZED VIEW analytics.mv_monthly_sales_summary AS
SELECT
    d.year_month,
    d.year_num,
    d.month_num,
    l.us_region,
    l.state_code,
    l.city,
    p.category,
    COUNT(DISTINCT f.order_id)    AS total_orders,
    SUM(f.quantity)               AS total_units,
    ROUND(SUM(f.line_revenue), 2) AS total_revenue
FROM analytics.fact_sales f
JOIN analytics.dim_date d     ON d.date_key = f.date_key
JOIN analytics.dim_location l ON l.location_id = f.location_id
JOIN analytics.dim_product p  ON p.product_id = f.product_id
GROUP BY d.year_month, d.year_num, d.month_num, l.us_region, l.state_code, l.city, p.category;

CREATE MATERIALIZED VIEW analytics.mv_product_performance AS
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.price_tier,
    p.list_price,
    COUNT(DISTINCT f.order_id)    AS orders_count,
    SUM(f.quantity)               AS total_units_sold,
    ROUND(SUM(f.line_revenue), 2) AS total_revenue
FROM analytics.fact_sales f
JOIN analytics.dim_product p ON p.product_id = f.product_id
GROUP BY p.product_id, p.product_name, p.category, p.price_tier, p.list_price;

CREATE OR REPLACE PROCEDURE analytics.refresh_all_views()
LANGUAGE plpgsql
AS $$
BEGIN
    REFRESH MATERIALIZED VIEW analytics.mv_monthly_sales_summary;
    REFRESH MATERIALIZED VIEW analytics.mv_product_performance;
END;
$$;

-- 7. Read-Only BI Analyst Role
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'bi_analyst') THEN
        CREATE ROLE bi_analyst NOLOGIN;
    END IF;
END
$$;

GRANT USAGE ON SCHEMA analytics TO bi_analyst;
GRANT SELECT ON ALL TABLES IN SCHEMA analytics TO bi_analyst;
ALTER DEFAULT PRIVILEGES IN SCHEMA analytics GRANT SELECT ON TABLES TO bi_analyst;

ANALYZE analytics.dim_date;
ANALYZE analytics.dim_product;
ANALYZE analytics.dim_location;
ANALYZE analytics.fact_sales;

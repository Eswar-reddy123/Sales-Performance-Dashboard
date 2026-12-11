-- ============================================================================
-- STEP 2.4: Clean, Quarantine, Transform & Load Normalized PostgreSQL Tables
-- ============================================================================
-- Reads raw.sales_all_data (or cleaned CSVs from Step 4), quarantines
-- invalid/duplicate lines into reject, and populates locations, products,
-- orders, and order_items.
-- ============================================================================

CREATE OR REPLACE FUNCTION raw.try_cast_ts_mdy(val TEXT)
RETURNS TIMESTAMP
LANGUAGE plpgsql
IMMUTABLE
AS $$
BEGIN
    IF TRIM(val) !~ '^\d{2}/\d{2}/\d{2} \d{2}:\d{2}$' THEN
        RETURN NULL;
    END IF;
    RETURN TO_TIMESTAMP(TRIM(val), 'MM/DD/YY HH24:MI');
EXCEPTION WHEN OTHERS THEN
    RETURN NULL;
END;
$$;

CREATE OR REPLACE FUNCTION raw.try_cast_numeric(val TEXT)
RETURNS NUMERIC
LANGUAGE plpgsql
IMMUTABLE
AS $$
BEGIN
    RETURN TRIM(val)::NUMERIC;
EXCEPTION WHEN OTHERS THEN
    RETURN NULL;
END;
$$;

BEGIN;

TRUNCATE TABLE reject.sales_all_data_errors RESTART IDENTITY;

CREATE TEMP TABLE tmp_staged_all_data ON COMMIT DROP AS
WITH parsed AS (
    SELECT
        raw_row_id,
        TRIM(order_id)                                                  AS raw_order_id,
        TRIM(product)                                                   AS clean_product_name,
        raw.try_cast_numeric(quantity_ordered)                          AS clean_qty,
        raw.try_cast_numeric(price_each)                                AS clean_price,
        raw.try_cast_ts_mdy(order_date)                                 AS clean_order_ts,
        TRIM(SPLIT_PART(purchase_address, ',', 1))                      AS clean_street,
        TRIM(SPLIT_PART(purchase_address, ',', 2))                      AS clean_city,
        SPLIT_PART(TRIM(SPLIT_PART(purchase_address, ',', 3)), ' ', 1)  AS clean_state,
        SPLIT_PART(TRIM(SPLIT_PART(purchase_address, ',', 3)), ' ', 2)  AS clean_zip,
        order_id                                                        AS orig_order_id,
        product                                                         AS orig_product,
        quantity_ordered                                                AS orig_qty,
        price_each                                                      AS orig_price,
        order_date                                                      AS orig_order_date,
        purchase_address                                                AS orig_address
    FROM raw.sales_all_data
),
deduped AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY raw_order_id, clean_product_name, clean_qty, clean_price, clean_order_ts, orig_address
            ORDER BY raw_row_id
        ) AS exact_dup_rn
    FROM parsed
),
validated AS (
    SELECT
        *,
        CASE
            WHEN NULLIF(raw_order_id, '') IS NULL AND NULLIF(clean_product_name, '') IS NULL
                THEN 'Blank / Empty CSV row'
            WHEN raw_order_id = 'Order ID'
                THEN 'Repeated CSV header row'
            WHEN raw_order_id !~ '^\d+$'
                THEN 'Invalid non-numeric Order ID'
            WHEN clean_order_ts IS NULL
                THEN 'Invalid Order Date'
            WHEN clean_qty IS NULL OR clean_qty <= 0 OR clean_qty <> TRUNC(clean_qty)
                THEN 'Invalid Quantity Ordered'
            WHEN clean_price IS NULL OR clean_price <= 0
                THEN 'Invalid Price Each'
            WHEN NULLIF(clean_city, '') IS NULL OR LENGTH(clean_state) <> 2 OR NULLIF(clean_zip, '') IS NULL
                THEN 'Malformed Purchase Address'
            WHEN exact_dup_rn > 1
                THEN 'Exact duplicate row'
            ELSE NULL
        END AS error_reason
    FROM deduped
)
SELECT * FROM validated;

INSERT INTO reject.sales_all_data_errors (
    raw_row_id, order_id, product, quantity_ordered,
    price_each, order_date, purchase_address, error_reason
)
SELECT
    raw_row_id, orig_order_id, orig_product, orig_qty,
    orig_price, orig_order_date, orig_address, error_reason
FROM tmp_staged_all_data
WHERE error_reason IS NOT NULL;

TRUNCATE TABLE order_items, orders, products, locations RESTART IDENTITY CASCADE;

INSERT INTO locations (city, state_code, postal_code)
SELECT DISTINCT
    clean_city,
    clean_state,
    clean_zip
FROM tmp_staged_all_data
WHERE error_reason IS NULL
ORDER BY clean_state, clean_city, clean_zip;

INSERT INTO products (product_name, category, list_price)
SELECT
    clean_product_name,
    CASE
        WHEN clean_product_name ILIKE '%Laptop%'         THEN 'Laptops'
        WHEN clean_product_name ILIKE '%Monitor%'        THEN 'Monitors'
        WHEN clean_product_name ILIKE '%Headphones%'
          OR clean_product_name ILIKE '%Airpods%'        THEN 'Audio'
        WHEN clean_product_name ILIKE '%Phone%'          THEN 'Phones'
        WHEN clean_product_name ILIKE '%Charging Cable%' THEN 'Charging Cables'
        WHEN clean_product_name ILIKE '%Batteries%'      THEN 'Batteries'
        WHEN clean_product_name ILIKE '%Washing Machine%'
          OR clean_product_name ILIKE '%Dryer%'          THEN 'Appliances'
        WHEN clean_product_name ILIKE '%TV%'             THEN 'TV & Home'
        ELSE 'Electronics'
    END AS category,
    MAX(clean_price) AS list_price
FROM tmp_staged_all_data
WHERE error_reason IS NULL
GROUP BY clean_product_name
ORDER BY clean_product_name;

INSERT INTO orders (order_id, order_ts, location_id, shipping_street)
SELECT DISTINCT ON (s.raw_order_id::BIGINT)
    s.raw_order_id::BIGINT,
    s.clean_order_ts,
    l.location_id,
    s.clean_street
FROM tmp_staged_all_data s
JOIN locations l
    ON l.city        = s.clean_city
   AND l.state_code  = s.clean_state
   AND l.postal_code = s.clean_zip
WHERE s.error_reason IS NULL
ORDER BY s.raw_order_id::BIGINT, s.raw_row_id;

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT
    s.raw_order_id::BIGINT,
    p.product_id,
    SUM(s.clean_qty::INT)::INT AS quantity,
    MAX(s.clean_price)         AS unit_price
FROM tmp_staged_all_data s
JOIN products p ON p.product_name = s.clean_product_name
WHERE s.error_reason IS NULL
GROUP BY s.raw_order_id::BIGINT, p.product_id;

INSERT INTO raw.etl_audit_log (pipeline_name, rows_read, rows_rejected, rows_loaded)
SELECT
    'all_data_csv_full_load',
    COUNT(*),
    COUNT(*) FILTER (WHERE error_reason IS NOT NULL),
    COUNT(*) FILTER (WHERE error_reason IS NULL)
FROM tmp_staged_all_data;

COMMIT;

-- Verification summary
SELECT * FROM raw.etl_audit_log ORDER BY run_id DESC LIMIT 3;
SELECT error_reason, COUNT(*) AS rejected_count FROM reject.sales_all_data_errors GROUP BY error_reason ORDER BY rejected_count DESC;

-- ============================================================================
-- STEP 2.2: Create Staging (raw), Quarantine (reject) & 3NF Production Tables
-- ============================================================================
-- Connect to 'sales_performance_db' before running this script.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS reject;

-- 1. Raw Staging Table (all TEXT so COPY never fails on dirty CSV rows)
DROP TABLE IF EXISTS raw.sales_all_data;
CREATE TABLE raw.sales_all_data (
    raw_row_id        SERIAL PRIMARY KEY,
    order_id          TEXT,
    product           TEXT,
    quantity_ordered  TEXT,
    price_each        TEXT,
    order_date        TEXT,
    purchase_address  TEXT,
    loaded_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. Quarantine Table (logs invalid/duplicate rows with error_reason)
DROP TABLE IF EXISTS reject.sales_all_data_errors;
CREATE TABLE reject.sales_all_data_errors (
    reject_id         SERIAL PRIMARY KEY,
    raw_row_id        INT,
    order_id          TEXT,
    product           TEXT,
    quantity_ordered  TEXT,
    price_each        TEXT,
    order_date        TEXT,
    purchase_address  TEXT,
    error_reason      TEXT NOT NULL,
    rejected_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 3. ETL Audit Log
CREATE TABLE IF NOT EXISTS raw.etl_audit_log (
    run_id            SERIAL PRIMARY KEY,
    pipeline_name     VARCHAR(100) NOT NULL,
    rows_read         INT NOT NULL,
    rows_rejected     INT NOT NULL,
    rows_loaded       INT NOT NULL,
    run_at            TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 4. Normalized 3NF Production Tables (public schema)
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS locations;

CREATE TABLE locations (
    location_id  SERIAL PRIMARY KEY,
    city         VARCHAR(80) NOT NULL,
    state_code   CHAR(2) NOT NULL,
    postal_code  VARCHAR(10) NOT NULL,
    CONSTRAINT uq_location_city_state_zip UNIQUE (city, state_code, postal_code)
);

CREATE TABLE products (
    product_id   SERIAL PRIMARY KEY,
    product_name VARCHAR(120) NOT NULL UNIQUE,
    category     VARCHAR(50) NOT NULL,
    list_price   NUMERIC(10, 2) NOT NULL CHECK (list_price > 0)
);

CREATE TABLE orders (
    order_id        BIGINT PRIMARY KEY,
    order_ts        TIMESTAMP NOT NULL,
    location_id     INT NOT NULL REFERENCES locations(location_id),
    shipping_street VARCHAR(150) NOT NULL
);

CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id      BIGINT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id    INT NOT NULL REFERENCES products(product_id),
    quantity      INT NOT NULL CHECK (quantity > 0),
    unit_price    NUMERIC(10, 2) NOT NULL CHECK (unit_price > 0),
    CONSTRAINT uq_order_product UNIQUE (order_id, product_id)
);

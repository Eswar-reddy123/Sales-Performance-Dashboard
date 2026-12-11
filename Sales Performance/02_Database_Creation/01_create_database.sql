-- ============================================================================
-- STEP 2.1: Create PostgreSQL Database (sales_performance_db)
-- ============================================================================
-- Run while connected to the default 'postgres' database.
-- ============================================================================

DROP DATABASE IF EXISTS sales_performance_db;

CREATE DATABASE sales_performance_db
    WITH
    ENCODING = 'UTF8'
    TEMPLATE = template0;

COMMENT ON DATABASE sales_performance_db IS
    'Sales Performance Analytics Database built from All_Data.csv';

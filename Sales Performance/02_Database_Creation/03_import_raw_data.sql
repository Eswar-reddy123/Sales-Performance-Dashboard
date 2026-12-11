-- ============================================================================
-- STEP 2.3: Import All_Data.csv into raw.sales_all_data
-- ============================================================================
-- Option A (psql CLI from "d:\Sales Performance"):
--   & "C:\Program Files\PostgreSQL\19\bin\psql.exe" -U postgres -d sales_performance_db -f "02_Database_Creation/03_import_raw_data.sql"
--
-- Option B (pgAdmin 4 GUI):
--   Right-click raw.sales_all_data -> Import/Export Data ->
--   File: d:\Sales Performance\All_Data.csv | Format: csv | Header: ON
--   Columns: order_id, product, quantity_ordered, price_each, order_date, purchase_address
-- ============================================================================

TRUNCATE TABLE raw.sales_all_data RESTART IDENTITY;

\copy raw.sales_all_data (order_id, product, quantity_ordered, price_each, order_date, purchase_address) FROM 'All_Data.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

SELECT COUNT(*) AS total_raw_rows FROM raw.sales_all_data;

# Step 5 – Power BI Data Import & Power Query Transformations

You can import the cleaned Sales Performance model into **Power BI Desktop** using either **PostgreSQL** (recommended) or the **cleaned CSVs** from Step 4.

---

## Option A: Connect Directly to PostgreSQL (`sales_performance_db`)
1. Open **Power BI Desktop** -> **Get Data** -> **Database** -> **PostgreSQL database**.
2. **Server:** `localhost:5432` | **Database:** `sales_performance_db`.
3. Choose **Import** mode (fastest for 185k rows) and sign in with `postgres` (or the read-only `bi_analyst` credentials).
4. In the Navigator, expand the **`analytics`** schema and select:
   - `analytics.dim_date`
   - `analytics.dim_product`
   - `analytics.dim_location`
   - `analytics.fact_sales`
5. Click **Transform Data** to verify column types in Power Query.

---

## Option B: Import Cleaned CSVs from Step 4
1. Open **Power BI Desktop** -> **Get Data** -> **Text/CSV**.
2. Import from `outputs/cleaned_data/`:
   - `locations.csv`
   - `products.csv`
   - `orders.csv`
   - `order_items.csv`

---

## Power Query Checklist (Applied Steps)
If transforming raw or cleaned tables in Power Query Editor:
1. **Use First Row as Headers** (`Table.PromoteHeaders`)
2. **Change Data Types**:
   - `order_id`, `quantity`, `date_key`, `order_hour` -> **Whole Number**
   - `unit_price`, `list_price`, `line_revenue` -> **Fixed Decimal Number** (Currency)
   - `order_ts`, `full_date` -> **Date/Time** or **Date**
3. **Trim & Clean Text** on `city`, `product_name`, `category`
4. **Extract Date Parts** (if starting from `orders.csv`):
   - `Date` (`Date.From([order_ts])`)
   - `Order Hour` (`Time.Hour([order_ts])`)
   - `DateKey` (`Number.From(Date.ToText(Date.From([order_ts]), "yyyyMMdd"))`)
5. **Close & Apply** to load into the Data Model (proceed to Step 6).

# Step 10 – Sales Performance Analytics Project Documentation

## 1. Executive Summary
This project implements an end-to-end **Sales Performance Analytics System** built on **PostgreSQL 19.0**, **Python (Pandas)**, and **Power BI**, analyzing **186,850 raw transaction lines** (`All_Data.csv`) across 10 US cities and 19 electronics SKUs.

After cleaning and quarantining **1,164 unusable/duplicate lines**, the production warehouse tracks **185,686 clean line items** representing **178,437 orders**, **208,812 units sold**, and **\$34,465,537.94 in realized revenue** (`\$193.15` Average Order Value).

---

## 2. Technology Stack
- **Database & SQL Engine:** PostgreSQL 19.0 (`psql`, pgAdmin 4, PL/pgSQL, B-tree Indexing, Materialized Views, RBAC)
- **Data Cleaning (Optional Dual Track):** Python 3 + Pandas (`04_Python_Data_Cleaning/clean_sales_data.py`) *and* pure SQL ETL (`02_Database_Creation/04_clean_and_load_tables.sql`)
- **BI & Visualization:** Power BI Desktop (Power Query, Star Schema, DAX) + standalone HTML Executive Dashboard (`08_Dashboard_Development/dashboard.html`)

---

## 3. End-to-End Architecture

```mermaid
flowchart LR
    A["1. All_Data.csv (186,850 lines)"] -->|"2. psql \copy"| B["raw.sales_all_data"]
    B -->|"3-4. SQL / Pandas Cleaning"| C{"Quality Gate"}
    C -->|"1,164 dirty/dup lines"| D["reject.sales_all_data_errors"]
    C -->|"185,686 clean lines"| E["public (3NF): locations, products, orders, order_items"]
    E -->|"5-6. Star Schema"| F["analytics: dim_date, dim_product, dim_location, fact_sales"]
    F -->|"7-8. DAX & Dashboard"| G["Power BI + dashboard.html"]
    G -->|"9. Insights"| H["Business Strategy & Recommendations"]
```

---

## 4. Ten-Step Methodology Summary

| Step | Folder | Deliverables |
| :-: | :--- | :--- |
| 1 | `01_Data_Collection/` | Data dictionary profiling `All_Data.csv` columns and 5 data quality defects |
| 2 | `02_Database_Creation/` | `sales_performance_db`, `raw`/`reject` schemas, `\copy` import, 3NF load |
| 3 | `03_SQL_Analysis/` | `SELECT/WHERE/GROUP BY`, `INNER/LEFT JOIN`, Subqueries/CTEs, Window Functions (`LAG`, `RANK`, `ROW_NUMBER`, `SUM OVER`) |
| 4 | `04_Python_Data_Cleaning/` | Pandas pipeline removing duplicates, nulls, bad types, and splitting addresses |
| 5 | `05_PowerBI_Data_Import/` | PostgreSQL & CSV Power Query import guide |
| 6 | `06_Data_Modelling/` | Star Schema (`dim_date`, `dim_product`, `dim_location`, `fact_sales`), indexes, MV refresh proc, `bi_analyst` role |
| 7 | `07_DAX_Calculations/` | 18 production DAX measures (KPIs, MoM/YTD Time Intelligence, Pareto 80/20, Ranks) |
| 8 | `08_Dashboard_Development/` | 3-page Power BI design spec + interactive `dashboard.html` |
| 9 | `09_Business_Insights/` | Revenue trends, hourly peaks, regional concentration, Pareto & Market Basket insights |
| 10 | `10_Project_Documentation/` | Complete project report (`PROJECT_REPORT.md`) |

---

## 5. Resume / Portfolio Highlights
- Engineered a **PostgreSQL 19** retail analytics warehouse ingesting **186,850 raw lines**, quarantining **1,164 dirty/duplicate records** into an audit schema, and normalizing **178,437 orders** into a **Kimball Star Schema**.
- Built advanced SQL (`LAG`, `DENSE_RANK`, `ROW_NUMBER`, Pareto cumulative `SUM() OVER`) and **18 Power BI DAX measures** uncovering peak sales hours (**12 PM & 7 PM**), regional concentration (**39.8% in CA**), and top cross-sell bundles (`iPhone + Lightning Cable`, `1,011` co-orders).

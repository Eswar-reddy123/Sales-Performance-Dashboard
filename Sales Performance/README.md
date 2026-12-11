# Sales Performance Analytics Project (10-Step Real-World Pipeline)
**Tech Stack:** PostgreSQL 19.0 &bull; Python (Pandas) &bull; Power BI (Power Query, Star Schema, DAX)  
**Dataset:** `All_Data.csv` (`186,850` raw lines -> `185,686` clean line items, `178,437` orders, `\$34.47M` revenue)

---

## 10-Step Project Structure

| Step | Folder | Description |
| :-: | :--- | :--- |
| **1** | `01_Data_Collection/` | [data_dictionary.md](01_Data_Collection/data_dictionary.md) — Understand `All_Data.csv` columns, grain, and quality defects. |
| **2** | `02_Database_Creation/` | Create `sales_performance_db` in PostgreSQL, load `All_Data.csv` via `\copy`, quarantine dirty rows, and populate 3NF tables. |
| **3** | `03_SQL_Analysis/` | Practice `SELECT/WHERE/GROUP BY`, `INNER/LEFT JOIN`, Subqueries & CTEs, and Window Functions (`LAG`, `RANK`, `ROW_NUMBER`, `SUM OVER`). |
| **4** | `04_Python_Data_Cleaning/` | [clean_sales_data.py](04_Python_Data_Cleaning/clean_sales_data.py) — Pandas script to remove duplicates, handle missing/bad values, cast types, and export clean CSVs. |
| **5** | `05_PowerBI_Data_Import/` | [README.md](05_PowerBI_Data_Import/README.md) — Power Query import steps from PostgreSQL (`analytics` schema) or cleaned CSVs. |
| **6** | `06_Data_Modelling/` | [star_schema.sql](06_Data_Modelling/star_schema.sql) & [data_model_guide.md](06_Data_Modelling/data_model_guide.md) — Star Schema (`dim_date`, `dim_product`, `dim_location`, `fact_sales`), indexes, and `1:*` relationships. |
| **7** | `07_DAX_Calculations/` | [dax_measures.dax](07_DAX_Calculations/dax_measures.dax) — 18 Power BI DAX KPI & Time Intelligence measures. |
| **8** | `08_Dashboard_Development/` | [dashboard_design_spec.md](08_Dashboard_Development/dashboard_design_spec.md) & interactive [dashboard.html](08_Dashboard_Development/dashboard.html). |
| **9** | `09_Business_Insights/` | [business_insights_report.md](09_Business_Insights/business_insights_report.md) — Revenue trends, hourly peaks, city concentration, and market basket insights. |
| **10** | `10_Project_Documentation/` | [PROJECT_REPORT.md](10_Project_Documentation/PROJECT_REPORT.md) — Portfolio-ready end-to-end documentation. |

---

## Quick Start (PostgreSQL Pipeline)
Run from `d:\Sales Performance` in PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\run_full_pipeline.ps1
```

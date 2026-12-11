# Step 8 – Dashboard Development Blueprint (Power BI & Web Preview)

A live interactive preview of the Executive Dashboard is available in [dashboard.html](dashboard.html). Use the specification below when building the 3-page report in **Power BI Desktop**.

---

## Page 1: Executive Sales Overview
- **Top KPI Cards (4):**
  1. `Total Revenue` (`$34.47M`)
  2. `Total Orders` (`178,437`)
  3. `Total Units Sold` (`208,812`)
  4. `Average Order Value (AOV)` (`$193.15`)
- **Visuals:**
  - **Line + Column Chart:** `year_month` on X-axis, `Total Revenue` (Bars) + `MoM Growth %` (Line).
  - **Horizontal Bar Chart:** Top 10 Cities (`city, state_code`) by `Total Revenue`.
  - **Donut Chart:** `Total Revenue` by `dim_product[category]`.
- **Slicers:** `dim_date[year_num]`, `dim_date[month_short]`, `dim_location[us_region]`, `dim_product[category]`.

---

## Page 2: Product Performance & Pareto (80/20)
- **Visuals:**
  - **Line & Stacked Column (Pareto) Chart:** `dim_product[product_name]` sorted descending by `Total Revenue` with `Pareto Cumulative %` on the secondary Y-axis.
  - **Matrix Table:** `category` -> `product_name` with `Total Units Sold`, `Total Revenue`, `Revenue % of Total`, `Product Revenue Rank`.
  - **Stacked Bar Chart:** Revenue vs Units Sold by `dim_product[price_tier]`.

---

## Page 3: Customer Timing & Regional Deep Dive
- **Visuals:**
  - **Area / Column Chart:** `fact_sales[order_hour]` (0–23) vs `Total Orders` and `Total Revenue` (highlighting 12 PM & 7 PM peaks).
  - **Bar Chart:** `Weekend Revenue` vs `Weekday Revenue` by `dim_date[day_short]`.
  - **Filled Map / Bubble Map:** `dim_location[city]` + `dim_location[state_code]` sized by `Total Revenue`.

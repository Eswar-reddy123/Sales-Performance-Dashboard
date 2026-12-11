# Step 1 – Data Collection & Understanding (`All_Data.csv`)

## 1. Dataset Identified
- **Source File:** `All_Data.csv` (located in the project root `d:\Sales Performance\All_Data.csv`)
- **Domain:** US Electronics Retail Sales Performance (Jan 2019 – Jan 2020)
- **File Size:** ~16.2 MB
- **Total Lines:** `186,851` lines (`1` top CSV header + `186,850` raw data lines)
- **Clean Unique Line Items:** `185,686` (`178,437` unique orders, `208,812` total units, `\$34,465,537.94` total revenue)

---

## 2. Raw Column Data Dictionary (`All_Data.csv`)

| # | Column Name | Raw Type | Example Value | Business Meaning | Target Normalized Table(s) |
| :-: | :--- | :--- | :--- | :--- | :--- |
| 1 | `Order ID` | String / Integer | `295665` | Unique identifier for a customer purchase order (one order can contain multiple products). | `orders`, `order_items` |
| 2 | `Product` | String | `Macbook Pro Laptop` | Product SKU name sold (19 distinct electronics/accessories SKUs). | `products` |
| 3 | `Quantity Ordered` | Integer | `1` | Number of units of that product bought in this line item. | `order_items` |
| 4 | `Price Each` | Decimal (`10,2`) | `1700` | Unit selling price in USD (`$2.99` to `$1,700.00`). | `products`, `order_items` |
| 5 | `Order Date` | Timestamp String | `12/30/19 00:01` | Purchase date and time in `MM/DD/YY HH:MM` format. | `orders`, `dim_date` |
| 6 | `Purchase Address` | Comma-separated String | `"136 Church St, New York City, NY 10001"` | Full shipping address (`Street, City, State ZIP`). | `orders` (`street`), `locations` (`city`, `state`, `zip`) |

---

## 3. Data Quality Issues Identified During Inspection
Before modeling or reporting, inspecting `All_Data.csv` uncovered **1,164 unusable/duplicate lines**:
1. **Blank / Empty Rows (`,,,,,`):** `545` rows with all NULL/empty values.
2. **Repeated Header Rows:** `355` rows inside the body repeating `Order ID,Product,Quantity Ordered,Price Each,Order Date,Purchase Address` (likely from merging 12 monthly CSV exports).
3. **Exact Duplicate Rows:** `264` identical duplicated line items.
4. **Split Same-Order Same-Product Lines:** `47` orders contain two separate lines for the same product; these are genuine quantities and are aggregated during load.
5. **Ambiguous City Names:** Both `Portland, OR` and `Portland, ME` exist, so location uniqueness must use `(city, state_code, postal_code)` rather than `city` alone.

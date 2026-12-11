# Step 4 – Python (Pandas) Data Cleaning

This folder contains the Pandas cleaning script [clean_sales_data.py](clean_sales_data.py) for `All_Data.csv`.

## What It Does
1. **Handle missing values:** Detects and quarantines `545` blank rows (`,,,,,`) and `355` repeated header rows.
2. **Identify incorrect values:** Validates numeric `Order ID`, integer `Quantity Ordered > 0`, `Price Each > 0`, and `MM/DD/YY HH:MM` timestamps.
3. **Change data types:** Converts text columns to `int64`, `float64`, and `datetime64`, and splits `Purchase Address` into `shipping_street`, `city`, `state_code`, and `postal_code`.
4. **Remove duplicates:** Removes `264` exact duplicate rows and aggregates `47` split same-order/same-product lines.
5. **Outputs:**
   - `outputs/python_rejected_rows.csv` (all `1,164` rejected rows with `error_reason`)
   - `outputs/cleaned_data/sales_cleaned_flat.csv`
   - `outputs/cleaned_data/locations.csv`, `products.csv`, `orders.csv`, `order_items.csv`

## How to Run
If Python is not installed yet on Windows:
```powershell
winget install Python.Python.3.12
```
Then install Pandas and run:
```powershell
pip install -r 04_Python_Data_Cleaning/requirements.txt
python 04_Python_Data_Cleaning/clean_sales_data.py
```
> **Note:** If you prefer pure SQL without installing Python, Step 2 (`02_Database_Creation/04_clean_and_load_tables.sql`) already performs the exact same cleaning inside PostgreSQL!

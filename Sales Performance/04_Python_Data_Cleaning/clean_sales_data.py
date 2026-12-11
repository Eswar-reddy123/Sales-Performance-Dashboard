"""
Step 4 – Python (Pandas) Data Cleaning Pipeline for All_Data.csv

Performs:
  1. Handle missing values (blank CSV lines & repeated headers)
  2. Identify incorrect values (bad dates, non-numeric IDs, qty <= 0, price <= 0)
  3. Change data types (int, float, datetime) & parse Purchase Address
  4. Remove exact duplicate rows
  5. Export rejected rows + cleaned normalized CSV tables for PostgreSQL / Power BI
"""

from pathlib import Path
import pandas as pd


BASE_DIR = Path(__file__).resolve().parent.parent
INPUT_CSV = BASE_DIR / "All_Data.csv"
OUT_DIR = BASE_DIR / "outputs" / "cleaned_data"
REJECT_CSV = BASE_DIR / "outputs" / "python_rejected_rows.csv"


def classify_category(product_name: str) -> str:
    """Map product names to clean business categories (Headphones before Phone)."""
    name = product_name.lower()
    if "laptop" in name:
        return "Laptops"
    if "monitor" in name:
        return "Monitors"
    if "headphones" in name or "airpods" in name:
        return "Audio"
    if "phone" in name:
        return "Phones"
    if "charging cable" in name:
        return "Charging Cables"
    if "batteries" in name:
        return "Batteries"
    if "washing machine" in name or "dryer" in name:
        return "Appliances"
    if "tv" in name:
        return "TV & Home"
    return "Electronics"


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    REJECT_CSV.parent.mkdir(parents=True, exist_ok=True)

    # Read raw CSV as strings first so malformed values can be audited safely
    df = pd.read_csv(INPUT_CSV, dtype=str, keep_default_na=False)
    raw_count = len(df)
    print(f"Raw lines read: {raw_count:,}")

    rejected_frames = []

    # 1. Handle missing / blank rows (,,,,,)
    is_blank = (df["Order ID"].str.strip() == "") & (df["Product"].str.strip() == "")
    if is_blank.any():
        r = df[is_blank].copy()
        r["error_reason"] = "Blank / Empty CSV row"
        rejected_frames.append(r)
        df = df[~is_blank].copy()

    # 2. Remove repeated header rows inside the dataset
    is_header = df["Order ID"].str.strip() == "Order ID"
    if is_header.any():
        r = df[is_header].copy()
        r["error_reason"] = "Repeated CSV header row"
        rejected_frames.append(r)
        df = df[~is_header].copy()

    # 3. Change data types & identify incorrect values
    df["Order ID_num"] = pd.to_numeric(df["Order ID"].str.strip(), errors="coerce")
    df["Quantity_num"] = pd.to_numeric(df["Quantity Ordered"].str.strip(), errors="coerce")
    df["Price_num"] = pd.to_numeric(df["Price Each"].str.strip(), errors="coerce")
    df["Order_ts"] = pd.to_datetime(
        df["Order Date"].str.strip(), format="%m/%d/%y %H:%M", errors="coerce"
    )

    invalid_mask = (
        df["Order ID_num"].isna()
        | df["Quantity_num"].isna()
        | (df["Quantity_num"] <= 0)
        | (df["Quantity_num"] % 1 != 0)
        | df["Price_num"].isna()
        | (df["Price_num"] <= 0)
        | df["Order_ts"].isna()
        | (df["Purchase Address"].str.strip() == "")
    )
    if invalid_mask.any():
        r = df[invalid_mask].iloc[:, :6].copy()
        r["error_reason"] = "Invalid data type or out-of-range value"
        rejected_frames.append(r)
        df = df[~invalid_mask].copy()

    # 4. Remove exact duplicate rows
    dup_mask = df.duplicated(
        subset=[
            "Order ID",
            "Product",
            "Quantity Ordered",
            "Price Each",
            "Order Date",
            "Purchase Address",
        ],
        keep="first",
    )
    if dup_mask.any():
        r = df[dup_mask].iloc[:, :6].copy()
        r["error_reason"] = "Exact duplicate row"
        rejected_frames.append(r)
        df = df[~dup_mask].copy()

    # Finalize clean types & parse Purchase Address -> Street, City, State, ZIP
    df["order_id"] = df["Order ID_num"].astype("int64")
    df["product_name"] = df["Product"].str.strip()
    df["quantity"] = df["Quantity_num"].astype("int64")
    df["unit_price"] = df["Price_num"].astype("float64").round(2)
    df["order_ts"] = df["Order_ts"]
    df["category"] = df["product_name"].apply(classify_category)

    addr_parts = df["Purchase Address"].str.split(",", n=2, expand=True)
    df["shipping_street"] = addr_parts[0].str.strip()
    df["city"] = addr_parts[1].str.strip()
    state_zip = addr_parts[2].str.strip().str.split(r"\s+", n=1, expand=True)
    df["state_code"] = state_zip[0].str.strip()
    df["postal_code"] = state_zip[1].str.strip()

    # Export rejected audit log
    rejected_df = pd.concat(rejected_frames, ignore_index=True) if rejected_frames else pd.DataFrame()
    rejected_df.to_csv(REJECT_CSV, index=False)

    # Export flat cleaned dataset
    clean_flat = df[
        [
            "order_id",
            "order_ts",
            "product_name",
            "category",
            "quantity",
            "unit_price",
            "shipping_street",
            "city",
            "state_code",
            "postal_code",
        ]
    ].copy()
    clean_flat["line_revenue"] = (clean_flat["quantity"] * clean_flat["unit_price"]).round(2)
    clean_flat.to_csv(OUT_DIR / "sales_cleaned_flat.csv", index=False)

    # Export normalized dimension & fact CSVs matching PostgreSQL / Power BI Star Schema
    locations = (
        df[["city", "state_code", "postal_code"]]
        .drop_duplicates()
        .sort_values(["state_code", "city", "postal_code"])
        .reset_index(drop=True)
    )
    locations.insert(0, "location_id", locations.index + 1)
    locations.to_csv(OUT_DIR / "locations.csv", index=False)

    products = (
        df.groupby(["product_name", "category"], as_index=False)["unit_price"]
        .max()
        .rename(columns={"unit_price": "list_price"})
        .sort_values("product_name")
        .reset_index(drop=True)
    )
    products.insert(0, "product_id", products.index + 1)
    products.to_csv(OUT_DIR / "products.csv", index=False)

    df_loc = df.merge(locations, on=["city", "state_code", "postal_code"], how="left")
    df_full = df_loc.merge(products[["product_id", "product_name"]], on="product_name", how="left")

    orders = (
        df_full[["order_id", "order_ts", "location_id", "shipping_street"]]
        .drop_duplicates(subset=["order_id"])
        .sort_values("order_id")
    )
    orders.to_csv(OUT_DIR / "orders.csv", index=False)

    order_items = (
        df_full.groupby(["order_id", "product_id"], as_index=False)
        .agg(quantity=("quantity", "sum"), unit_price=("unit_price", "max"))
        .sort_values(["order_id", "product_id"])
        .reset_index(drop=True)
    )
    order_items.insert(0, "order_item_id", order_items.index + 1)
    order_items.to_csv(OUT_DIR / "order_items.csv", index=False)

    print(f"Clean rows:    {len(clean_flat):,}")
    print(f"Rejected rows: {len(rejected_df):,} -> {REJECT_CSV}")
    print(f"Unique orders: {len(orders):,}")
    print(f"Total revenue: ${clean_flat['line_revenue'].sum():,.2f}")
    print(f"Cleaned CSVs exported to: {OUT_DIR}")


if __name__ == "__main__":
    main()

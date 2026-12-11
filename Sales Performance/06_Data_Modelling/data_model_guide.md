# Step 6 – Data Modelling (Star Schema Relationships)

## Star Schema Architecture (`analytics` schema & Power BI Model View)

```mermaid
erDiagram
    dim_date ||--o{ fact_sales : "date_key (1:*)"
    dim_product ||--o{ fact_sales : "product_id (1:*)"
    dim_location ||--o{ fact_sales : "location_id (1:*)"

    dim_date {
        int date_key PK
        date full_date
        int year_num
        int quarter_num
        int month_num
        string year_month
        string day_short
        boolean is_weekend
    }
    dim_product {
        int product_id PK
        string product_name
        string category
        decimal list_price
        string price_tier
    }
    dim_location {
        int location_id PK
        string city
        string state_code
        string postal_code
        string us_region
    }
    fact_sales {
        int order_item_id PK
        bigint order_id
        int date_key FK
        int order_hour
        int product_id FK
        int location_id FK
        int quantity
        decimal unit_price
        decimal line_revenue
    }
```

---

## Power BI Relationship Rules
1. **Cardinality:** All three relationships are **One-to-Many (`1:*`)** from Dimension -> Fact.
2. **Cross-Filter Direction:** **Single** (Dimensions filter `fact_sales`; avoid bidirectional filters to prevent ambiguity).
3. **Mark as Date Table:** Right-click `dim_date` -> **Mark as date table** -> select `full_date`.
4. **Hide Foreign Keys:** Hide `date_key`, `product_id`, `location_id` in `fact_sales` from Report View so users slice only by Dimensions.

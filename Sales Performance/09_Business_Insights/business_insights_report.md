# Step 9 – Business Insights & Recommendations

All insights below are derived directly from the **185,686 clean line items** (`178,437` orders, `208,812` units, **\$34,465,537.94** total revenue) in `All_Data.csv`.

---

## 1. Monthly Revenue Trends & Seasonality
- **Holiday Peak (Q4):** **December 2019** is the highest-grossing month at **\$4,608,295.70** (`24,004` orders), followed by **October 2019** (**\$3,734,777.86**) and **November 2019** (**\$3,197,875.05**). Together, Q4 generates **\$11.54M (33.5% of total revenue)**.
- **Spring Surge:** **April 2019** ranks 3rd overall (**\$3,389,217.98**), signaling strong spring refresh demand.
- **Slowest Months:** **January 2019** (**\$1,812,742.87**) and **September 2019** (**\$2,094,465.69**) represent post-holiday and pre-Q4 troughs (note: `2020-01` contains only `31` spillover orders from Jan 1 early morning).
- **Action:** Ramp up inventory and paid search budgets 3–4 weeks ahead of **April** and **October–December**, and run bundle discounts during **January** and **September** to smooth cash flow.

---

## 2. Customer Buying Patterns (Time of Day)
- **Dual Daily Peaks:** Order volume climbs sharply from 8 AM, hits a midday peak at **11:00 AM – 1:00 PM** (`12 PM = 12,082 orders / $2.31M`), dips slightly in mid-afternoon, and reaches its **all-time daily peak at 7:00 PM (19:00)** with **12,377 orders (\$2,411,971.14)**.
- **Overnight Trough:** 2:00 AM – 5:00 AM averages fewer than `1,300` orders/hour.
- **Action:** Schedule email/SMS promotions and flash deals between **10:30 AM – 12:30 PM** and **6:00 PM – 8:00 PM**, and concentrate live customer support shifts during those same windows.

---

## 3. Geographic & Regional Performance
- **California Dominance:** **San Francisco, CA** (**\$8,254,743.55**, `42,898` orders) and **Los Angeles, CA** (**\$5,448,304.28**, `28,498` orders) together generate **\$13.70M (39.8% of total US revenue)**.
- **East Coast Hubs:** **New York City, NY** (**\$4.66M**) and **Boston, MA** (**\$3.66M**) form the next tier.
- **City Disambiguation Insight:** **Portland, OR** (`$1.87M`) is 4.16× larger than **Portland, ME** (`$0.45M`). Grouping only by city name would corrupt regional reporting — normalizing by `(city, state_code, postal_code)` prevents this error.
- **Action:** Prioritize West Coast fulfillment hubs (San Francisco & LA) to cut shipping times for ~40% of revenue, and run targeted acquisition campaigns in mid-tier growth cities (**Austin, TX** & **Portland, OR**).

---

## 4. Product Category & Pareto (80/20) Performance
- **High-Ticket Drivers:** **Macbook Pro Laptop** alone brings in **\$8,032,500.00 (23.3% of all revenue)** despite only `4,725` units sold. Together, the **top 6 SKUs** (`Macbook Pro`, `iPhone`, `ThinkPad`, `Google Phone`, `27in 4K Monitor`, `34in Ultrawide Monitor`) account for **\$25.06M (72.7% of total revenue)**.
- **High-Volume Traffic Builders:** **AAA Batteries (4-pack)** (`30,986` units) and **AA Batteries (4-pack)** (`27,615` units), plus **USB-C** (`23,931` units) and **Lightning Charging Cables** (`23,169` units), drive the highest unit velocity and customer repeat visits.

---

## 5. Market Basket (Cross-Sell Bundles)
Customers buying smartphones frequently purchase accessories in the exact same order:
1. **iPhone + Lightning Charging Cable:** `1,011` co-orders
2. **Google Phone + USB-C Charging Cable:** `997` co-orders
3. **iPhone + Wired Headphones:** `462` co-orders
4. **Google Phone + Wired Headphones:** `422` co-orders
5. **iPhone + Apple Airpods Headphones:** `373` co-orders
- **Action:** Add **"Frequently Bought Together" 1-click checkout bundles** pairing phones with matching cables and headphones (5–10% accessory bundle discount) to lift **Average Order Value** above `\$193.15`.

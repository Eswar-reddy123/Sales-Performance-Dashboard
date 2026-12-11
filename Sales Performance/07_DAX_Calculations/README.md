# Step 7 – DAX Calculations Guide

All Power BI KPIs and analytical measures are defined in [dax_measures.dax](dax_measures.dax).

## How to Organize Measures in Power BI
1. Click **Home -> Enter Data** -> name the empty table `_Measures` -> **Load**.
2. Create each measure from `dax_measures.dax` inside `_Measures` (organizing into display folders: `01 Core KPIs`, `02 Time Intelligence`, `03 Ranking & Pareto`, `04 Behavior`).
3. Delete the dummy `Column1` in `_Measures` so Power BI promotes `_Measures` to a clean **Measures Group** icon at the top of the Data pane.

## Formatting Quick Reference
| Measure | Format | Decimal Places |
| :--- | :--- | :-: |
| `Total Revenue`, `AOV`, `Previous Month Revenue`, `YTD Revenue` | Currency (`$`) | 2 |
| `Total Orders`, `Total Units Sold`, `Multi-Item Orders` | Whole Number (`#,##0`) | 0 |
| `MoM Growth %`, `Revenue % of Total`, `Pareto Cumulative %`, `Multi-Item Order Rate %` | Percentage (`0.00%`) | 2 |

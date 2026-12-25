# Hospital Supply Chain & Inventory: SQL Analysis

SQL analysis of the Kaggle "Hospital Supply Chain" dataset, using SQLite (DB Browser for SQLite). It is a companion to my [Power BI dashboard](https://github.com/Alhassanjalloh-blip/supply-chain-dashboard) built on the same data. The SQL results match the dashboard figures.

## Data

| Table | Rows | Description |
|---|---|---|
| `inventory` | 500 | Daily stock records (1 Oct 2024 to 12 Feb 2026): stock level, minimum required, maximum capacity, unit cost, daily usage, restock lead time, vendor |
| `vendors` | 3 | Vendor name, listed average lead time, cost per item |

Table definitions and all queries are in [`supply_chain_queries.sql`](supply_chain_queries.sql).

## Definitions

- **Below minimum:** `Current_Stock < Min_Required`
- **Overstock:** `Current_Stock > Max_Capacity`
- **Days of supply:** `Current_Stock / Avg_Usage_Per_Day`
- **Under lead time:** days of supply shorter than `Restock_Lead_Time`

## Queries and findings

| # | Query | SQL skills | Result |
|---|---|---|---|
| 1 | Row count check | `COUNT` | 500 records |
| 2 | Stock status split | `CASE`, `GROUP BY`, subquery | 54.2% within range, 37.2% overstock, 8.6% below minimum |
| 3 | Average stock and lead time by item | `GROUP BY`, `AVG` | IV Drip has the highest average stock (2,563) and the longest lead time (16.5 days) |
| 4 | Listed vs observed lead time by vendor | `INNER JOIN` | MedSupplies lists 5 days but records show 15.6; EquipMed lists 30 but records show 14.8; HealthTools is close (15.0 vs 14.9) |
| 5 | Records with stock cover below lead time | `WHERE` with calculated column | 299 records (59.8%) |
| 6 | Below-minimum records for items with above-average stock | Subquery, `HAVING` | IV Drip 11, Gloves 6, X-ray Machine 6 |
| 7 | Below-minimum records by month | `strftime`, `GROUP BY` | 14 months with shortages, peak of 6 in Nov 2025 |
| 8 | Stock value by item type | `SUM` | Consumable 7.32bn, Equipment 5.55bn (12.87bn total) |
| 9 | Under-lead-time records by vendor | `JOIN`, `CASE` inside `SUM` | MedSupplies 109 of 188, EquipMed 98 of 156, HealthTools 92 of 156 |

## Screenshots

![Stock status](images/02_stock_status.jpg)
![Average stock by item](images/03_avg_stock_by_item.png)
![Vendor lead time join](images/04_vendor_lead_time_join.png)
![Under lead time](images/05_under_lead_time.png)
![Subquery](images/06_subquery_below_min.png)
![Below minimum by month](images/07_below_min_by_month.png)
![Stock value by type](images/08_stock_value_by_type.png)
![Under lead time by vendor](images/09_under_lead_time_by_vendor.png)

## Key takeaways

1. More than half of the records (59.8%) hold less stock than the restock lead time would require, even though only 8.6% are below the minimum level. Looking only at minimum stock would miss most of the risk.
2. Overstock is common (37.2% of records), so stock is unevenly distributed rather than simply low.
3. Vendor-listed lead times do not match the lead times recorded in the inventory data for two of the three vendors.

## Limitations

- The data appears synthetic (very large stock values and unit costs), so the findings show the method, not real hospital performance.
- Shortages are spread across months with no clear trend, so I make no trend claim.
- The vendor table lists one item per vendor, but inventory records link items to vendors differently. The join uses `Vendor_ID` only, so vendor-level comparisons should be read with caution.

## How to reproduce

1. Download the dataset from Kaggle and open DB Browser for SQLite.
2. Run the `CREATE TABLE` statements from `supply_chain_queries.sql`.
3. Import `inventory_data.csv` and `vendor_data.csv` into `inventory` and `vendors`.
4. Run the queries one at a time.

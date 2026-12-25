-- Hospital Supply Chain & Inventory: SQL analysis (SQLite)
-- Tables: inventory (500 rows), vendors (3 rows)

-- 0. Create the tables (run this first, then import the CSVs into them)
CREATE TABLE inventory (
    Date TEXT, Item_ID INTEGER, Item_Type TEXT, Item_Name TEXT,
    Current_Stock INTEGER, Min_Required INTEGER, Max_Capacity INTEGER,
    Unit_Cost REAL, Avg_Usage_Per_Day INTEGER, Restock_Lead_Time INTEGER,
    Vendor_ID TEXT
);
CREATE TABLE vendors (
    Vendor_ID TEXT, Vendor_Name TEXT, Item_Supplied TEXT,
    Avg_Lead_Time INTEGER, Cost_Per_Item REAL,
    Last_Order_Date TEXT, Next_Delivery_Date TEXT
);

-- 1. Row count check (expected: 500)
SELECT COUNT(*) AS total_records FROM inventory;

-- 2. Stock status split (CASE + GROUP BY)
-- Expected: Within range 271, Overstock 186, Below minimum 43
SELECT
    CASE
        WHEN Current_Stock < Min_Required THEN 'Below minimum'
        WHEN Current_Stock > Max_Capacity THEN 'Overstock'
        ELSE 'Within range'
    END AS stock_status,
    COUNT(*) AS records,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM inventory), 1) AS pct_of_records
FROM inventory
GROUP BY stock_status
ORDER BY records DESC;

-- 3. Average stock and lead time by item (GROUP BY, AVG)
SELECT
    Item_Name,
    COUNT(*) AS records,
    ROUND(AVG(Current_Stock), 0) AS avg_stock,
    ROUND(AVG(Restock_Lead_Time), 1) AS avg_lead_time_days
FROM inventory
GROUP BY Item_Name
ORDER BY avg_stock DESC;

-- 4. Vendor-listed lead time vs observed lead time (INNER JOIN)
SELECT
    v.Vendor_Name,
    COUNT(*) AS records,
    ROUND(AVG(i.Restock_Lead_Time), 1) AS observed_lead_time,
    ROUND(AVG(v.Avg_Lead_Time), 1) AS listed_lead_time
FROM inventory i
INNER JOIN vendors v ON i.Vendor_ID = v.Vendor_ID
GROUP BY v.Vendor_Name;

-- 5. Records where days of supply is shorter than lead time
-- Expected: 299 records (59.8%)
SELECT
    COUNT(*) AS under_lead_time,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM inventory), 1) AS pct_of_records
FROM inventory
WHERE (Current_Stock * 1.0 / Avg_Usage_Per_Day) < Restock_Lead_Time;

-- 6. Below-minimum records for items with above-average stock (subquery)
SELECT Item_Name, COUNT(*) AS below_min_records
FROM inventory
WHERE Current_Stock < Min_Required
  AND Item_Name IN (
      SELECT Item_Name
      FROM inventory
      GROUP BY Item_Name
      HAVING AVG(Current_Stock) > (SELECT AVG(Current_Stock) FROM inventory)
  )
GROUP BY Item_Name;

-- 7. Below-minimum records by month (date function)
SELECT strftime('%Y-%m', Date) AS month, COUNT(*) AS below_min_records
FROM inventory
WHERE Current_Stock < Min_Required
GROUP BY month
ORDER BY month;

-- 8. Stock value by item type, in billions (SUM)
-- Expected: Consumable 7.32, Equipment 5.55 (total 12.87)
SELECT
    Item_Type,
    ROUND(SUM(Current_Stock * Unit_Cost) / 1e9, 2) AS stock_value_bn
FROM inventory
GROUP BY Item_Type;

-- 9. Records under lead time, by vendor (JOIN + CASE inside SUM)
SELECT
    v.Vendor_Name,
    COUNT(*) AS records,
    SUM(CASE WHEN (i.Current_Stock * 1.0 / i.Avg_Usage_Per_Day) < i.Restock_Lead_Time
             THEN 1 ELSE 0 END) AS under_lead_time
FROM inventory i
JOIN vendors v ON i.Vendor_ID = v.Vendor_ID
GROUP BY v.Vendor_Name
ORDER BY under_lead_time DESC;

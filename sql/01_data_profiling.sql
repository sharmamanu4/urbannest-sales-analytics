-- ============================================================
-- UrbanNest Sales Analytics | 01_data_profiling.sql
-- Purpose: Explore the raw dataset and identify data quality issues
-- before writing any cleaning logic.
-- ============================================================

USE urbannest_sales;

-- Row count
SELECT COUNT(*) AS total_rows FROM sales_raw;

-- Sample rows
SELECT * FROM sales_raw LIMIT 20;

-- Distinct values to spot inconsistencies
SELECT DISTINCT category FROM sales_raw ORDER BY category;
SELECT DISTINCT city FROM sales_raw ORDER BY city;
SELECT DISTINCT channel FROM sales_raw;

-- Null / blank check across key columns
SELECT
    SUM(customer_name = '' OR customer_name IS NULL) AS blank_names,
    SUM(discount_pct = '' OR discount_pct IS NULL)   AS blank_discount,
    SUM(CAST(quantity AS SIGNED) <= 0)                AS bad_quantity
FROM sales_raw;

-- Duplicate order_ids
SELECT order_id, COUNT(*) AS cnt
FROM sales_raw
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Verify quantity is always numeric text (sanity check)
SELECT quantity FROM sales_raw WHERE quantity NOT REGEXP '^-?[0-9]+$';

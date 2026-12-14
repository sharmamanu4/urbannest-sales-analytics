-- ============================================================
-- UrbanNest Sales Analytics | 03_data_cleaning.sql
-- Purpose: Build sales_clean from sales_raw, resolving every
-- data quality issue identified in 01_data_profiling.sql.
--
-- Requires: proper_case() function from 02_proper_case_function.sql
-- ============================================================

USE urbannest_sales;

DROP TABLE IF EXISTS sales_clean;

CREATE TABLE sales_clean AS
SELECT DISTINCT                                  -- removes exact duplicate rows

    order_id,

    -- order_date: raw data mixes YYYY-MM-DD, DD-MM-YYYY, and DD/MM/YYYY vs MM/DD/YYYY
    -- (the last two look identical in shape, so we can't rely on REGEXP alone --
    --  we inspect the actual digit value to decide which format applies)
    CASE
        WHEN order_date REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
            THEN STR_TO_DATE(order_date, '%Y-%m-%d')
        WHEN order_date REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
            THEN STR_TO_DATE(order_date, '%d-%m-%Y')
        WHEN order_date REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
            THEN
                CASE
                    WHEN CAST(SUBSTRING(order_date, 4, 2) AS UNSIGNED) > 12
                        THEN STR_TO_DATE(order_date, '%m/%d/%Y')
                    ELSE STR_TO_DATE(order_date, '%d/%m/%Y')
                END
        ELSE NULL
    END AS order_date,

    customer_id,

    -- blank -> real NULL, plus trim stray whitespace
    NULLIF(TRIM(customer_name), '') AS customer_name,

    -- standardize casing/spacing using custom function
    proper_case(city) AS city,
    region,
    channel,
    proper_case(category) AS category,
    sub_category,

    -- cast text columns to real numeric types
    CAST(quantity AS SIGNED) AS quantity,
    CAST(unit_price AS DECIMAL(10,2)) AS unit_price,

    -- blank discount treated as 0% (defensible business assumption)
    COALESCE(CAST(NULLIF(discount_pct, '') AS DECIMAL(5,2)), 0) AS discount_pct,

    CAST(sales AS DECIMAL(12,2)) AS sales,
    CAST(profit AS DECIMAL(12,2)) AS profit,
    payment_method

FROM sales_raw
WHERE CAST(quantity AS SIGNED) > 0;          -- drop invalid quantity rows (data entry errors)

-- ---------- Verification ----------
SELECT COUNT(*) FROM sales_clean;                              -- expect ~5970
SELECT DISTINCT category FROM sales_clean ORDER BY category;   -- expect exactly 5
SELECT DISTINCT city FROM sales_clean ORDER BY city;            -- expect exactly 13
SELECT COUNT(*) FROM sales_clean WHERE order_date IS NULL;     -- expect 0
SELECT COUNT(*) FROM sales_clean WHERE quantity <= 0;           -- expect 0
SELECT COUNT(*) FROM sales_clean WHERE discount_pct IS NULL;    -- expect 0

-- ---------- Handoff view for Power BI ----------
CREATE OR REPLACE VIEW vw_urbannest_sales AS
SELECT * FROM sales_clean;

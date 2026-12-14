-- ============================================================
-- UrbanNest Sales Analytics | 04_sales_performance_analysis.sql
-- Purpose: Trend analysis, growth rates, top products
-- ============================================================

USE urbannest_sales;

-- Monthly sales trend
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month,
       SUM(sales) AS total_sales,
       COUNT(DISTINCT order_id) AS total_orders
FROM sales_clean
GROUP BY month
ORDER BY month;

-- Month-over-month growth % (window function: LAG)
SELECT month, total_sales,
       LAG(total_sales) OVER (ORDER BY month) AS prev_month_sales,
       ROUND(
           (total_sales - LAG(total_sales) OVER (ORDER BY month))
           / LAG(total_sales) OVER (ORDER BY month) * 100, 2
       ) AS mom_growth_pct
FROM (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS month, SUM(sales) AS total_sales
    FROM sales_clean
    GROUP BY month
) t
ORDER BY month;

-- Top 10 products by sales
SELECT sub_category, SUM(sales) AS total_sales, SUM(quantity) AS units_sold
FROM sales_clean
GROUP BY sub_category
ORDER BY total_sales DESC
LIMIT 10;

-- Sales by day of week
SELECT DAYNAME(order_date) AS day_of_week, SUM(sales) AS total_sales
FROM sales_clean
GROUP BY day_of_week
ORDER BY total_sales DESC;

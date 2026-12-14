-- ============================================================
-- UrbanNest Sales Analytics | 05_revenue_breakdown_analysis.sql
-- Purpose: Revenue grouping, percentages, regional ranking,
-- profit margin analysis
-- ============================================================

USE urbannest_sales;

-- Revenue by category with % of total
SELECT category, SUM(sales) AS revenue,
       ROUND(SUM(sales) * 100.0 / (SELECT SUM(sales) FROM sales_clean), 2) AS pct_of_total
FROM sales_clean
GROUP BY category
ORDER BY revenue DESC;

-- Revenue by region and channel
SELECT region, channel, SUM(sales) AS revenue
FROM sales_clean
GROUP BY region, channel
ORDER BY region, revenue DESC;

-- Revenue by city, ranked within region (window function: RANK + PARTITION BY)
SELECT region, city, SUM(sales) AS revenue,
       RANK() OVER (PARTITION BY region ORDER BY SUM(sales) DESC) AS rank_in_region
FROM sales_clean
GROUP BY region, city
ORDER BY region, rank_in_region;

-- Profit margin by category
SELECT category,
       SUM(sales) AS revenue,
       SUM(profit) AS profit,
       ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct
FROM sales_clean
GROUP BY category
ORDER BY profit_margin_pct DESC;

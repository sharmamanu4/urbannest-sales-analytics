# UrbanNest — Business & Sales Analytics Project

End-to-end sales analytics project for **UrbanNest**, a fictional Indian home
& lifestyle retail chain, built to demonstrate the full analyst workflow:
raw data → SQL cleaning → SQL analysis → Power BI dashboard.

![Sales Performance Dashboard](screenshots/page1_sales_performance.png)
![Revenue Breakdown Dashboard](screenshots/page2_revenue_breakdown.png)

> Replace the two images above with your own exported screenshots before
> pushing — see the **Screenshots** section below.

---

## Project Overview

| | |
|---|---|
| **Business** | UrbanNest — home & lifestyle retail, 13 Indian cities, 3 sales channels |
| **Time period** | Jan 2023 – Dec 2024 |
| **Dataset size** | ~6,090 raw rows (synthetic, intentionally messy) → 5,970 cleaned rows |
| **Tools** | MySQL Workbench, Power BI Desktop, DAX |
| **Goals** | (1) Sales Performance Analysis — trends, aggregation, filtering. (2) Revenue Breakdown Dashboard — grouping, percentages, storytelling |

The dataset was intentionally generated with realistic data-quality issues
(inconsistent casing, mixed date formats, duplicates, blank fields, invalid
entries) so the cleaning work in this project is genuine, not decorative.

---

## Project Structure

```
urbannest-project/
├── README.md
├── dataset/
│   └── urbannest_sales_raw.csv        # raw synthetic dataset (~6,090 rows)
├── sql/
│   ├── 01_data_profiling.sql          # explore & identify data quality issues
│   ├── 02_proper_case_function.sql    # custom MySQL function for text casing
│   ├── 03_data_cleaning.sql           # builds sales_clean + vw_urbannest_sales
│   ├── 04_sales_performance_analysis.sql
│   └── 05_revenue_breakdown_analysis.sql
├── powerbi/
│   ├── UrbanNest_Dashboard.pbix       # add your saved Power BI file here
│   ├── dax_measures.md                # all DAX measures, documented
│   └── urbannest_theme.json           # custom Power BI color theme
└── screenshots/
    ├── page1_sales_performance.png
    └── page2_revenue_breakdown.png
```

---

## 1. Data Cleaning (SQL)

Raw data was loaded into MySQL as `TEXT` columns to preserve every
inconsistency for genuine cleaning practice. Issues identified during
profiling (`01_data_profiling.sql`):

| Issue | Scope | Fix applied |
|---|---|---|
| Inconsistent casing/spacing in `category`, `city` | ~5% / ~4% of rows | Custom `proper_case()` MySQL function |
| Mixed `order_date` formats (`YYYY-MM-DD`, `DD-MM-YYYY`, `DD/MM/YYYY`, `MM/DD/YYYY`) | ~3% of rows | `REGEXP` pattern matching + digit inspection to disambiguate `DD/MM` vs `MM/DD` |
| Blank `customer_name`, `discount_pct` | ~3% each | `TRIM` + `NULLIF` → real `NULL`; discount defaulted to 0 via `COALESCE` |
| Exact duplicate rows | ~1.5% | `SELECT DISTINCT` |
| Invalid `quantity` (0 or negative) | ~0.5% | Excluded via `WHERE` filter |

**Key debugging notes** (also documented inline in the SQL files):
- `DD/MM/YYYY` and `MM/DD/YYYY` are textually identical in shape — resolved
  by inspecting whether the middle two digits exceed 12 (an impossible
  month), rather than assuming one format for all rows.
- MySQL's `CHAR(1)` type silently strips trailing spaces on read, which
  broke the custom `proper_case()` function's space-detection logic.
  Fixed by using `VARCHAR(1)` instead.

Final output: a `sales_clean` table and a `vw_urbannest_sales` view, used as
the single source of truth for both the SQL analysis queries and the
Power BI report.

---

## 2. Analysis (SQL)

**Sales Performance** (`04_sales_performance_analysis.sql`):
- Monthly sales trend
- Month-over-month growth % using `LAG() OVER (ORDER BY month)`
- Top 10 products by revenue
- Sales by day of week

**Revenue Breakdown** (`05_revenue_breakdown_analysis.sql`):
- Revenue by category with % of total (subquery for grand total)
- Revenue by region × channel
- City ranking within region using `RANK() OVER (PARTITION BY region ...)`
- Profit margin % by category

---

## 3. Power BI Dashboard

Two report pages, connected live to MySQL via `vw_urbannest_sales`.

### Page 1 — Sales Performance
- 4 KPI cards: Total Sales, Total Orders, Avg Order Value, Profit Margin %
- Monthly Sales Trend (line chart)
- Top 10 Products by Sales (bar chart)
- Slicers: Year, Category, Channel

### Page 2 — Revenue Breakdown
- 4 KPI cards: Total Sales, Total Profit, Profit Margin %, Top Category (dynamic label)
- Revenue Share by Category (donut chart)
- Revenue by Region & Channel (stacked bar chart)
- City Performance by Region (bubble map — hardcoded lat/long coordinates
  to avoid Bing geocoding ambiguity on city names)

### DAX highlights
- Dynamic `DateTable` built with `CALENDAR()` + `ADDCOLUMNS()`, marked as
  an official Date Table for time-intelligence functions
- `MoM Growth %` / `YoY Growth %` using `DATEADD` / `SAMEPERIODLASTYEAR`
- `City Rank in Region` using `RANKX` + `SELECTEDVALUE` + `ALLSELECTED`
  (DAX equivalent of the SQL `PARTITION BY` ranking)

Full measure list with explanations: [`powerbi/dax_measures.md`](powerbi/dax_measures.md)

---

## Key Insights

- **Electronics (42.3%) and Furniture (35.6%)** together drive ~78% of
  total revenue — the business is highly concentrated in two categories.
- **South region leads** with ₹3.59 crore in revenue, ahead of West, North,
  and East (all within ~5% of each other).
- **Online is the leading channel** across every region.
- Overall **profit margin sits at 26.31%**, with category-level margins
  varying — see `05_revenue_breakdown_analysis.sql`.

---

## How to Reproduce

1. Import `dataset/urbannest_sales_raw.csv` into a MySQL table named
   `sales_raw` (all columns as TEXT) inside a database named `urbannest_sales`.
2. Run the SQL scripts in `sql/` **in numeric order** (01 → 05).
3. Open `powerbi/UrbanNest_Dashboard.pbix` in Power BI Desktop, or rebuild
   the report using `powerbi/dax_measures.md` as a reference, connecting to
   the `vw_urbannest_sales` view created in step 2.

---

## Author

Built as a portfolio project to practice end-to-end SQL data cleaning,
analytical SQL (window functions, subqueries), and Power BI/DAX dashboard
development.

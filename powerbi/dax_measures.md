# UrbanNest Power BI — DAX Measures Reference

All measures are stored in a dedicated `_Measures` table (empty helper table:
`_Measures = ROW("Placeholder", 1)`).

## Date Table

```dax
DateTable =
VAR MinDate = MIN ( vw_urbannest_sales[order_date] )
VAR MaxDate = MAX ( vw_urbannest_sales[order_date] )
RETURN
ADDCOLUMNS (
    CALENDAR ( MinDate, MaxDate ),
    "Year", YEAR ( [Date] ),
    "Month", FORMAT ( [Date], "MMMM" ),
    "Month No", MONTH ( [Date] ),
    "Year-Month", FORMAT ( [Date], "YYYY-MMM" ),
    "Quarter", "Q" & FORMAT ( [Date], "Q" ),
    "Weekday", FORMAT ( [Date], "dddd" ),
    "Is Weekend", IF ( WEEKDAY ( [Date], 2 ) > 5, "Yes", "No" )
)
```

```dax
YearMonthSort = YEAR ( DateTable[Date] ) * 100 + MONTH ( DateTable[Date] )
```
`Year-Month` column uses **Sort by Column → YearMonthSort** so it displays in
chronological, not alphabetical, order.

`DateTable` is marked as an official **Date Table** (Date column), and related
to `vw_urbannest_sales[order_date]` as a Many-to-One, single-direction,
active relationship.

## Core Measures

```dax
Total Sales = SUM ( vw_urbannest_sales[sales] )

Total Profit = SUM ( vw_urbannest_sales[profit] )

Total Orders = DISTINCTCOUNT ( vw_urbannest_sales[order_id] )

Avg Order Value = DIVIDE ( [Total Sales], [Total Orders], 0 )

Profit Margin % = DIVIDE ( [Total Profit], [Total Sales], 0 )
```

## Time Intelligence

```dax
MoM Growth % =
VAR CurrentMonthSales = [Total Sales]
VAR PreviousMonthSales =
    CALCULATE (
        [Total Sales],
        DATEADD ( DateTable[Date], -1, MONTH )
    )
RETURN
    DIVIDE ( CurrentMonthSales - PreviousMonthSales, PreviousMonthSales, 0 )
```

```dax
YoY Growth % =
VAR CurrentYearSales = [Total Sales]
VAR PreviousYearSales =
    CALCULATE (
        [Total Sales],
        SAMEPERIODLASTYEAR ( DateTable[Date] )
    )
RETURN
    DIVIDE ( CurrentYearSales - PreviousYearSales, PreviousYearSales, 0 )
```

## Top Category (Page 2 KPI)

```dax
Top Category Sales =
CALCULATE (
    [Total Sales],
    TOPN ( 1, VALUES ( vw_urbannest_sales[category] ), [Total Sales], DESC )
)

Top Category Name =
CALCULATE (
    SELECTEDVALUE ( vw_urbannest_sales[category] ),
    TOPN ( 1, VALUES ( vw_urbannest_sales[category] ), [Total Sales], DESC )
)

Top Category % = DIVIDE ( [Top Category Sales], [Total Sales] )

Top Category Label =
VAR pct = FORMAT ( [Top Category %], "0.0%" )
VAR catName = [Top Category Name]
RETURN catName & "  (" & pct & ")"
```

## City Ranking (Page 2 map / table)

```dax
City Rank in Region =
VAR CurrentRegion = SELECTEDVALUE ( vw_urbannest_sales[region] )
RETURN
RANKX (
    FILTER (
        ALLSELECTED ( vw_urbannest_sales[city], vw_urbannest_sales[region] ),
        vw_urbannest_sales[region] = CurrentRegion
    ),
    CALCULATE ( [Total Sales] )
)
```

```dax
Region Order =
SWITCH (
    SELECTEDVALUE ( vw_urbannest_sales[region] ),
    "East", 1,
    "North", 2,
    "South", 3,
    "West", 4,
    5
)

City Sort Key = [Region Order] * 10 + [City Rank in Region]
```

## City Geocoding (Map visual — Page 2)

Hardcoded lat/long avoids Bing text-geocoding mis-locating ambiguous
city names (e.g. "Patna" was once resolved to Iran during development).

```dax
City Lat =
SWITCH (
    vw_urbannest_sales[city],
    "Chennai", 13.0827, "Coimbatore", 11.0168, "Bengaluru", 12.9716,
    "Hyderabad", 17.3850, "Mumbai", 19.0760, "Pune", 18.5204,
    "Ahmedabad", 23.0225, "Delhi", 28.7041, "Jaipur", 26.9124,
    "Lucknow", 26.8467, "Kolkata", 22.5726, "Bhubaneswar", 20.2961,
    "Patna", 25.5941,
    BLANK ()
)

City Long =
SWITCH (
    vw_urbannest_sales[city],
    "Chennai", 80.2707, "Coimbatore", 76.9558, "Bengaluru", 77.5946,
    "Hyderabad", 78.4867, "Mumbai", 72.8777, "Pune", 73.8567,
    "Ahmedabad", 72.5714, "Delhi", 77.1025, "Jaipur", 75.7873,
    "Lucknow", 80.9462, "Kolkata", 88.3639, "Bhubaneswar", 85.8245,
    "Patna", 85.1376,
    BLANK ()
)
```

## Verified Reference Values (unfiltered)

| Measure | Value |
|---|---|
| Total Sales | ₹11,49,57,397 |
| Total Orders | 5,970 |
| Avg Order Value | ₹19,256 |
| Total Profit | ₹3,02,40,000 (approx.) |
| Profit Margin % | 26.31% |
| Top Category | Electronics — 42.28% |

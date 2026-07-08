# Task 6: Sales Trend Analysis Using Aggregations

**Internship:** Elevate Labs — Data Analyst Internship
**Objective:** Analyze monthly revenue and order volume using SQL aggregations.

## Dataset

[Sample Superstore Dataset](https://www.kaggle.com/datasets/vivek468/superstore-dataset-final) (Kaggle) — 9,994 order line items spanning 2014–2017.

Mapped to the task's expected `orders` schema:

| Task column  | Superstore column |
|--------------|-------------------|
| `order_id`   | `Order ID`        |
| `order_date` | `Order Date`      |
| `amount`     | `Sales`           |
| `product_id` | `Product ID`      |

## Tools

SQLite (via Python `sqlite3`). Queries are written to be portable — PostgreSQL/MySQL equivalents are noted as comments in `queries.sql` since date-extraction syntax differs slightly across engines.

## Files in this repo

- `queries.sql` — full SQL script (monthly aggregation, top-3-months, NULL checks, COUNT(*) vs COUNT(DISTINCT) demo, average order value)
- `results_monthly_revenue.csv` — output of the core monthly revenue + order volume query (48 rows, Jan 2014–Dec 2017)
- `results_top3_months.csv` — output of the top-3-months-by-revenue query
- `monthly_trend_chart.png` — revenue and order volume trend chart
- `Sample_-_Superstore.csv` — raw dataset

## Approach

1. Loaded the CSV into a SQLite table named `orders`, renaming columns to match the task's schema (`order_id`, `order_date`, `amount`, `product_id`).
2. Converted `Order Date` from `M/D/YYYY` text to ISO `YYYY-MM-DD` so SQLite's `strftime()` could extract year/month correctly.
3. Grouped by year-month using `strftime('%Y-%m', order_date)`, aggregating revenue with `SUM(amount)` and order volume with `COUNT(DISTINCT order_id)` — the `DISTINCT` matters because Superstore has multiple line items per order, so a plain `COUNT(*)` would overcount orders.
4. Sorted with `ORDER BY` for the trend view, and separately with `ORDER BY total_revenue DESC LIMIT 3` for the top-3-months question.
5. Checked for NULLs in `amount`, `order_date`, and `order_id` before trusting the aggregates (this dataset had none, but it's a mandatory step on any new dataset).

## Key Results

**Top 3 months by revenue:**

| Month   | Revenue     |
|---------|-------------|
| 2017-11 | $118,447.82 |
| 2016-12 | $96,999.04  |
| 2017-09 | $87,866.65  |

**Observed trend:** Revenue and order volume both show a clear seasonal spike in November each year (likely holiday shopping), and a general upward trend year-over-year from 2014 to 2017. See `monthly_trend_chart.png`.

## Interview Questions — Answers

**1. How do you group data by month and year?**
Extract the year and month from the date column and use them in `GROUP BY`. In SQLite: `strftime('%Y-%m', order_date)`. In PostgreSQL: `EXTRACT(YEAR FROM order_date), EXTRACT(MONTH FROM order_date)`. In MySQL: `YEAR(order_date), MONTH(order_date)`.

**2. What's the difference between COUNT(\*) and COUNT(DISTINCT col)?**
`COUNT(*)` counts all rows in the group, including duplicates. `COUNT(DISTINCT col)` counts only unique values in that column. In this dataset, `COUNT(*)` counts line items, while `COUNT(DISTINCT order_id)` counts actual unique orders — an order with 3 products would count as 3 with `COUNT(*)` but 1 with `COUNT(DISTINCT order_id)`.

**3. How do you calculate monthly revenue?**
`SUM(amount)` grouped by year and month: `SELECT strftime('%Y-%m', order_date), SUM(amount) FROM orders GROUP BY 1`.

**4. What are aggregate functions in SQL?**
Functions that operate on a set of rows and return a single summary value — e.g. `SUM()`, `COUNT()`, `AVG()`, `MIN()`, `MAX()`. They're typically paired with `GROUP BY` to summarize per category (here, per month) rather than across the whole table.

**5. How to handle NULLs in aggregates?**
Most aggregate functions (`SUM`, `AVG`, `COUNT(col)`) automatically ignore NULLs — they don't error out, but they also don't count them. `COUNT(*)` is the exception, since it counts rows regardless of NULLs. If NULLs represent missing values that matter (e.g., missing revenue), it's worth checking their count first (see query 6 in `queries.sql`) and deciding whether to filter them out with `WHERE col IS NOT NULL` or replace them with `COALESCE(col, 0)` before aggregating, depending on what makes sense for the analysis.

**6. What's the role of ORDER BY and GROUP BY?**
`GROUP BY` collapses rows into groups (e.g., one row per month) so aggregate functions can summarize each group. `ORDER BY` sorts the final result set — here, either chronologically by month for a trend view, or by revenue descending to find top-performing months.

**7. How do you get the top 3 months by sales?**
Aggregate revenue per month, then sort descending and limit to 3 rows:
```sql
SELECT strftime('%Y-%m', order_date) AS year_month, SUM(amount) AS total_revenue
FROM orders
GROUP BY year_month
ORDER BY total_revenue DESC
LIMIT 3;
```

## Outcome

Practiced grouping data by time period and analyzing revenue/volume trends using SQL aggregate functions — the foundation for any monthly/quarterly business reporting task.

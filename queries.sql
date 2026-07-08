-- ============================================================
-- TASK 6: Sales Trend Analysis Using Aggregations
-- Dataset: online_sales (orders table: order_id, order_date, amount, product_id)
-- Source table built from Kaggle "Sample Superstore Dataset"
-- Tool: SQLite (syntax notes for PostgreSQL/MySQL included where it differs)
-- ============================================================


-- ------------------------------------------------------------
-- 0. Table structure (for reference)
-- ------------------------------------------------------------
-- CREATE TABLE orders (
--     order_id     TEXT,
--     order_date   DATE,
--     amount       REAL,
--     product_id   TEXT
--     -- plus other Superstore columns (customer, region, category, etc.)
-- );


-- ------------------------------------------------------------
-- 1. Monthly Revenue and Order Volume (core task query)
-- ------------------------------------------------------------
-- SQLite: use strftime() to pull year/month from order_date
-- PostgreSQL equivalent: EXTRACT(YEAR FROM order_date), EXTRACT(MONTH FROM order_date)
-- MySQL equivalent: YEAR(order_date), MONTH(order_date)

SELECT
    strftime('%Y', order_date) AS sales_year,
    strftime('%m', order_date) AS sales_month,
    SUM(amount)                AS total_revenue,
    COUNT(DISTINCT order_id)   AS order_volume
FROM orders
GROUP BY sales_year, sales_month
ORDER BY sales_year, sales_month;


-- ------------------------------------------------------------
-- 2. Same query, formatted as a single "YYYY-MM" sortable label
--    (handy for charting month-over-month trends)
-- ------------------------------------------------------------
SELECT
    strftime('%Y-%m', order_date) AS year_month,
    SUM(amount)                   AS total_revenue,
    COUNT(DISTINCT order_id)      AS order_volume
FROM orders
GROUP BY year_month
ORDER BY year_month;


-- ------------------------------------------------------------
-- 3. Top 3 months by total revenue (Interview Q7)
-- ------------------------------------------------------------
SELECT
    strftime('%Y-%m', order_date) AS year_month,
    SUM(amount)                   AS total_revenue
FROM orders
GROUP BY year_month
ORDER BY total_revenue DESC
LIMIT 3;


-- ------------------------------------------------------------
-- 4. Revenue for a specific time period (task hint 'f': limit to a period)
--    Example: Year 2017 only
-- ------------------------------------------------------------
SELECT
    strftime('%Y-%m', order_date) AS year_month,
    SUM(amount)                   AS total_revenue,
    COUNT(DISTINCT order_id)      AS order_volume
FROM orders
WHERE strftime('%Y', order_date) = '2017'
GROUP BY year_month
ORDER BY year_month;


-- ------------------------------------------------------------
-- 5. COUNT(*) vs COUNT(DISTINCT order_id) demo (Interview Q2)
--    Superstore has multiple line items per order, so COUNT(*)
--    counts rows (line items), while COUNT(DISTINCT order_id)
--    counts unique orders. This is exactly why the task hint
--    specifies COUNT(DISTINCT order_id) for "order volume."
-- ------------------------------------------------------------
SELECT
    strftime('%Y-%m', order_date) AS year_month,
    COUNT(*)                      AS total_line_items,
    COUNT(DISTINCT order_id)      AS unique_orders
FROM orders
GROUP BY year_month
ORDER BY year_month;


-- ------------------------------------------------------------
-- 6. NULL handling check (Interview Q5)
--    SUM()/COUNT() ignore NULLs automatically. This query verifies
--    whether any NULLs exist in the key columns used for aggregation.
--    (This Superstore dataset has none, but the check is good practice
--    on any new dataset before trusting aggregate results.)
-- ------------------------------------------------------------
SELECT
    SUM(CASE WHEN amount IS NULL THEN 1 ELSE 0 END)     AS null_amounts,
    SUM(CASE WHEN order_date IS NULL THEN 1 ELSE 0 END) AS null_dates,
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END)   AS null_order_ids
FROM orders;


-- ------------------------------------------------------------
-- 7. Average order value per month (bonus: shows trend beyond total revenue)
-- ------------------------------------------------------------
SELECT
    strftime('%Y-%m', order_date)        AS year_month,
    ROUND(SUM(amount) * 1.0
        / COUNT(DISTINCT order_id), 2)   AS avg_order_value,
    COUNT(DISTINCT order_id)             AS order_volume
FROM orders
GROUP BY year_month
ORDER BY year_month;

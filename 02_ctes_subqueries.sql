-- Day 2: CTEs and subqueries on Global Superstore (MySQL)
USE practice;

-- =====================================================================
-- Q1: Customers whose total sales are higher than the average
--     customer's total sales
-- =====================================================================
WITH customer_totals AS (
    SELECT customer_name, SUM(sales) AS total_sales
    FROM global_superstore
    GROUP BY customer_name
)
SELECT customer_name, ROUND(total_sales, 2) AS total_sales
FROM customer_totals
WHERE total_sales > (SELECT AVG(total_sales) FROM customer_totals)
ORDER BY total_sales DESC;
-- Result: 353 of 795 customers; the average customer total is 15,902.52
-- Note: the average must be taken over customer totals, not over order rows.


-- =====================================================================
-- Q2: Total sales, profit and profit margin % by market
-- =====================================================================
WITH market_summary AS (
    SELECT market,
           SUM(sales)  AS total_sales,
           SUM(profit) AS total_profit
    FROM global_superstore
    GROUP BY market
)
SELECT market,
       ROUND(total_sales, 2)  AS total_sales,
       ROUND(total_profit, 2) AS total_profit,
       ROUND(total_profit / NULLIF(total_sales, 0) * 100, 2) AS profit_margin_pct
FROM market_summary
ORDER BY profit_margin_pct DESC;
-- Insight: APAC has the highest sales, but Canada has the best margin (26.62%)
-- and EMEA the weakest (5.45%).


-- =====================================================================
-- Q3: Sub-categories that made a loss in any market
-- =====================================================================
WITH market_subcat AS (
    SELECT market, sub_category, SUM(profit) AS total_profit
    FROM global_superstore
    GROUP BY market, sub_category
)
SELECT market, sub_category, ROUND(total_profit, 2) AS total_profit
FROM market_subcat
WHERE total_profit < 0
ORDER BY total_profit;
-- Result: 7 loss-making combinations.
-- Insight: Tables lose money in EU, APAC, US and LATAM, so Tables is a
-- pricing/discount problem across markets, not a single-market issue.


-- =====================================================================
-- Q4: Products that were never sold with a discount
-- =====================================================================
SELECT DISTINCT product_id, product_name
FROM global_superstore g
WHERE NOT EXISTS (
    SELECT 1
    FROM global_superstore d
    WHERE d.product_id = g.product_id
      AND d.discount > 0
)
ORDER BY product_id;
-- Result: 2,020 product IDs were never discounted.
-- Why NOT EXISTS: it is safe with NULLs, unlike NOT IN, which returns
-- nothing if the subquery contains a NULL.


-- =====================================================================
-- Q5: Year-over-year sales growth % (two CTEs + self-join,
--     no window functions)
-- =====================================================================
WITH yearly AS (
    SELECT YEAR(order_date) AS order_year, SUM(sales) AS total_sales
    FROM global_superstore
    GROUP BY YEAR(order_date)
)
SELECT cur.order_year,
       ROUND(cur.total_sales, 2)  AS total_sales,
       ROUND(prev.total_sales, 2) AS prev_year_sales,
       ROUND((cur.total_sales - prev.total_sales)
             / NULLIF(prev.total_sales, 0) * 100, 2) AS growth_pct
FROM yearly cur
LEFT JOIN yearly prev
       ON cur.order_year = prev.order_year + 1
ORDER BY cur.order_year;
-- Result: 2012 +18.50%, 2013 +27.20%, 2014 +26.25% (2011 has no previous year)
-- LEFT JOIN keeps 2011 in the output with a NULL growth value.

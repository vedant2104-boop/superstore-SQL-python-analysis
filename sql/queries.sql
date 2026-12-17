-- Superstore Sales Analysis: SQL queries (SQLite dialect)
-- Table: orders (one row per product line in an order)
-- Columns: row_id, order_id, order_date, ship_date, ship_mode, customer_id, customer_name, segment,
--          country, city, state, postal_code, region, product_id, category, sub_category,
--          product_name, sales, quantity, discount, profit

-- ============================================================
-- Q1. Overall KPIs
-- Business question: How big is the business and how profitable is it?
-- ============================================================
SELECT
    ROUND(SUM(sales), 2)                                  AS total_sales,
    ROUND(SUM(profit), 2)                                 AS total_profit,
    ROUND(100.0 * SUM(profit) / SUM(sales), 2)            AS profit_margin_pct,
    COUNT(DISTINCT order_id)                              AS orders,
    COUNT(DISTINCT customer_id)                           AS customers,
    ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2)       AS avg_order_value
FROM orders;

-- ============================================================
-- Q2. Yearly sales, profit and growth (CTE + LAG window function)
-- Business question: Is the business growing, and is it getting more profitable?
-- ============================================================
WITH yearly AS (
    SELECT strftime('%Y', order_date) AS year,
           SUM(sales)  AS sales,
           SUM(profit) AS profit
    FROM orders
    GROUP BY year
)
SELECT year,
       ROUND(sales, 0)                                        AS sales,
       ROUND(profit, 0)                                       AS profit,
       ROUND(100.0 * profit / sales, 1)                       AS margin_pct,
       ROUND(100.0 * (sales - LAG(sales) OVER (ORDER BY year))
             / LAG(sales) OVER (ORDER BY year), 1)            AS sales_growth_pct
FROM yearly
ORDER BY year;

-- ============================================================
-- Q3. Profit by sub-category with ranking (RANK window function)
-- Business question: Which product lines make money and which lose it?
-- ============================================================
SELECT category,
       sub_category,
       ROUND(SUM(sales), 0)                         AS sales,
       ROUND(SUM(profit), 0)                        AS profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 1)   AS margin_pct,
       RANK() OVER (ORDER BY SUM(profit) DESC)      AS profit_rank
FROM orders
GROUP BY category, sub_category
ORDER BY profit_rank;

-- ============================================================
-- Q4. Impact of discounting (CASE WHEN)
-- Business question: Do bigger discounts hurt profit?
-- ============================================================
SELECT CASE
           WHEN discount = 0    THEN '1. No discount'
           WHEN discount <= 0.2 THEN '2. 1-20%'
           WHEN discount <= 0.4 THEN '3. 21-40%'
           ELSE                      '4. Over 40%'
       END                                          AS discount_band,
       COUNT(*)                                     AS line_items,
       ROUND(SUM(sales), 0)                         AS sales,
       ROUND(SUM(profit), 0)                        AS profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 1)   AS margin_pct
FROM orders
GROUP BY discount_band
ORDER BY discount_band;

-- ============================================================
-- Q5. Profit margin by region and category
-- Business question: Where are the weak spots geographically?
-- ============================================================
SELECT region,
       category,
       ROUND(SUM(sales), 0)                         AS sales,
       ROUND(SUM(profit), 0)                        AS profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 1)   AS margin_pct
FROM orders
GROUP BY region, category
ORDER BY margin_pct;

-- ============================================================
-- Q6. Monthly sales with 3-month moving average (window frame)
-- Business question: Is there seasonality?
-- ============================================================
WITH monthly AS (
    SELECT strftime('%Y-%m', order_date) AS year_month,
           SUM(sales) AS sales
    FROM orders
    GROUP BY year_month
)
SELECT year_month,
       ROUND(sales, 0) AS sales,
       ROUND(AVG(sales) OVER (ORDER BY year_month
                              ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 0) AS moving_avg_3m
FROM monthly
ORDER BY year_month;

-- ============================================================
-- Q7. Customer concentration (NTILE + window SUM)
-- Business question: Do a few customers drive most of the sales (Pareto check)?
-- ============================================================
WITH customer_sales AS (
    SELECT customer_id, SUM(sales) AS sales
    FROM orders
    GROUP BY customer_id
),
ranked AS (
    SELECT customer_id, sales,
           NTILE(10) OVER (ORDER BY sales DESC) AS decile
    FROM customer_sales
)
SELECT decile,
       COUNT(*)                                                  AS customers,
       ROUND(SUM(sales), 0)                                      AS sales,
       ROUND(100.0 * SUM(sales) / SUM(SUM(sales)) OVER (), 1)    AS pct_of_total_sales
FROM ranked
GROUP BY decile
ORDER BY decile;

-- ============================================================
-- Q8. Ten worst products by profit
-- Business question: Which individual products lose the most money?
-- ============================================================
SELECT product_name,
       sub_category,
       COUNT(*)                         AS line_items,
       ROUND(SUM(sales), 0)             AS sales,
       ROUND(SUM(profit), 0)            AS profit,
       ROUND(AVG(discount) * 100, 0)    AS avg_discount_pct
FROM orders
GROUP BY product_name, sub_category
ORDER BY profit ASC
LIMIT 10;

-- ============================================================
-- Q9. Ten least profitable states and their average discount
-- Business question: Is discounting linked to loss-making states?
-- ============================================================
SELECT state,
       ROUND(SUM(sales), 0)             AS sales,
       ROUND(SUM(profit), 0)            AS profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 1) AS margin_pct,
       ROUND(AVG(discount) * 100, 1)    AS avg_discount_pct
FROM orders
GROUP BY state
ORDER BY profit ASC
LIMIT 10;

-- ============================================================
-- Q10. Delivery time by ship mode (date arithmetic)
-- Business question: Does each ship mode deliver on its promise?
-- ============================================================
SELECT ship_mode,
       COUNT(DISTINCT order_id)                                              AS orders,
       ROUND(AVG(julianday(ship_date) - julianday(order_date)), 1)           AS avg_days_to_ship,
       MIN(CAST(julianday(ship_date) - julianday(order_date) AS INT))        AS min_days,
       MAX(CAST(julianday(ship_date) - julianday(order_date) AS INT))        AS max_days
FROM orders
GROUP BY ship_mode
ORDER BY avg_days_to_ship;

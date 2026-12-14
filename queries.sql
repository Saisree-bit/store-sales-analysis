-- Store sales analysis: SQL queries
-- Tables: sales (cleaned billing lines) and suppliers (supplier per product).
-- Both tables are created in Notebook/sql_analysis.ipynb.


-- 1. Preview the key columns
SELECT date, product, quantity, revenue
FROM sales
LIMIT 5;


-- 2. Confirm the Unknown payment-mode fix is present
SELECT COUNT(*) AS unknown_payments
FROM sales
WHERE payment_mode = 'Unknown';


-- 3. Largest sales lines by revenue
SELECT bill_no, date, product, quantity, revenue
FROM sales
ORDER BY revenue DESC, date
LIMIT 5;


-- 4. Revenue and profit per product, most profitable first
SELECT product,
       SUM(revenue) AS total_revenue,
       SUM(profit)  AS total_profit
FROM sales
GROUP BY product
ORDER BY total_profit DESC;


-- 5. Profit margin per product (100.0 avoids integer division)
SELECT product,
       SUM(revenue) AS total_revenue,
       SUM(profit)  AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(revenue), 1) AS margin_pct
FROM sales
GROUP BY product
ORDER BY margin_pct DESC, product;


-- 6. Monthly revenue per trading day, so months of different length compare fairly
SELECT month,
       SUM(revenue) AS total_revenue,
       COUNT(DISTINCT date) AS days,
       ROUND(1.0 * SUM(revenue) / COUNT(DISTINCT date)) AS revenue_per_day
FROM sales
GROUP BY month
ORDER BY month;


-- 7. Weekday revenue per day, in calendar order
SELECT weekday,
       SUM(revenue) AS total_revenue,
       COUNT(DISTINCT date) AS days,
       ROUND(1.0 * SUM(revenue) / COUNT(DISTINCT date)) AS revenue_per_day
FROM sales
GROUP BY weekday
ORDER BY CASE weekday
           WHEN 'Monday'    THEN 1
           WHEN 'Tuesday'   THEN 2
           WHEN 'Wednesday' THEN 3
           WHEN 'Thursday'  THEN 4
           WHEN 'Friday'    THEN 5
           WHEN 'Saturday'  THEN 6
           ELSE 7
         END;


-- 8. Ten highest-revenue days (the festival week stands out)
SELECT date,
       weekday,
       SUM(revenue) AS daily_revenue
FROM sales
GROUP BY date, weekday
ORDER BY daily_revenue DESC
LIMIT 10;


-- 9. Join: attach each sales line to its supplier
SELECT s.date, s.product, sup.supplier, s.revenue
FROM sales AS s
JOIN suppliers AS sup ON s.product = sup.product
LIMIT 5;


-- 10. Join check: row count must equal the sales table (34463)
SELECT COUNT(*) AS joined_rows
FROM sales AS s
JOIN suppliers AS sup ON s.product = sup.product;


-- 11. Revenue, profit and margin per supplier
SELECT sup.supplier,
       SUM(s.revenue) AS total_revenue,
       SUM(s.profit)  AS total_profit,
       ROUND(100.0 * SUM(s.profit) / SUM(s.revenue), 1) AS margin_pct
FROM sales AS s
JOIN suppliers AS sup ON s.product = sup.product
GROUP BY sup.supplier
ORDER BY total_profit DESC;
-- Title: Y-on-Y Growth Rate
-- Source: DataLemur
-- Link: https://datalemur.com/questions/yoy-growth-rate
-- Difficulty: Hard
-- Dialect: PostgreSQL
-- Patterns: aggregation, offset, dates
-- Note: Sum spend per product and year, LAG ordered by year for last year's spend, then the percent change.

WITH product_yearly AS
(
  SELECT product_id,
    EXTRACT(YEAR FROM transaction_date) AS yr,
    SUM(spend) AS curr_year_spend
  FROM user_transactions
  GROUP BY product_id,
    EXTRACT(YEAR FROM transaction_date)
), product_curr_prev AS
(
  SELECT py.*,
    LAG(curr_year_spend) OVER(PARTITION BY product_id ORDER BY yr) AS prev_year_spend
  FROM product_yearly AS py
)
SELECT yr AS year,
  product_id,
  curr_year_spend,
  prev_year_spend,
  ROUND((curr_year_spend - prev_year_spend) / prev_year_spend * 100, 2) AS yoy_rate
FROM product_curr_prev
ORDER BY product_id, yr;

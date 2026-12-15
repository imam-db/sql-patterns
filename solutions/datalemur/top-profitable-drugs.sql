-- Title: Pharmacy Analytics (Part 1)
-- Source: DataLemur
-- Link: https://datalemur.com/questions/top-profitable-drugs
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: aggregation
-- Note: GROUP BY drug, compute sales minus cost, sort descending, and LIMIT 3.

SELECT drug,
  SUM(total_sales) - SUM(cogs)  AS total_profit
FROM pharmacy_sales
GROUP BY drug
ORDER BY total_profit DESC
LIMIT 3;

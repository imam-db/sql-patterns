-- Title: Pharmacy Analytics (Part 3)
-- Source: DataLemur
-- Link: https://datalemur.com/questions/total-drugs-sales
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: aggregation
-- Note: SUM sales per manufacturer, divide to millions, format with CONCAT, and sort by the rounded total.

SELECT manufacturer,
  CONCAT('$',ROUND(SUM(total_sales)/1000000,0), ' million') AS sale
FROM pharmacy_sales
GROUP BY manufacturer
ORDER BY ROUND(SUM(total_sales)/1000000,0) DESC;

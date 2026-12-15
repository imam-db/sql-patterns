-- Title: Pharmacy Analytics (Part 2)
-- Source: DataLemur
-- Link: https://datalemur.com/questions/non-profitable-drugs
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: aggregation, cte
-- Note: Compute profit per drug with HAVING below zero, then aggregate by manufacturer to count drugs and total loss.

WITH manufacturer_drug AS
(
SELECT manufacturer,
  drug,
  SUM(total_sales) - SUM(cogs) AS total_loss
FROM pharmacy_sales
GROUP BY manufacturer,
  drug
HAVING SUM(total_sales) - SUM(cogs)  < 0
ORDER BY total_loss
)
SELECT manufacturer,
  COUNT(drug) AS drug_count,
  SUM(total_loss) * -1 AS total_loss
FROM manufacturer_drug
GROUP BY manufacturer
ORDER BY total_loss DESC;

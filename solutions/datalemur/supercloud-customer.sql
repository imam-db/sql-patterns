-- Title: Supercloud Customer
-- Source: DataLemur
-- Link: https://datalemur.com/questions/supercloud-customer
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: aggregation
-- Note: Count distinct product categories per customer and keep customers whose count equals the total number of categories.

WITH customer_category AS
(
  SELECT cc.customer_id,
    COUNT(DISTINCT p.product_category) AS total_category
  FROM customer_contracts AS cc
  INNER JOIN products AS p
    ON cc.product_id = p.product_id
  GROUP BY cc.customer_id
)
SELECT customer_id
FROM customer_category
WHERE total_category = (SELECT COUNT(DISTINCT product_category) FROM products);

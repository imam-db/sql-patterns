-- Title: Highest-Grossing Items
-- Source: DataLemur
-- Link: https://datalemur.com/questions/sql-highest-grossing
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: aggregation, ranking
-- Note: Sum spend per category and product, then RANK within each category and keep the top two.

WITH category_product AS
(
SELECT category,
        product,
        SUM(spend) AS total_spend
FROM product_spend
WHERE transaction_date BETWEEN '2022-01-01' AND '2022-12-31'
GROUP BY category,
  product
),
product_sorting AS
(
SELECT category,
        product,
        total_spend,
        RANK() OVER(PARTITION BY category ORDER BY total_spend DESC) AS ranking
FROM category_product
)

SELECT category,
        product,
        total_spend
FROM product_sorting
WHERE ranking IN (1,2);

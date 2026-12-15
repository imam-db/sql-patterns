-- Title: Swapped Food Delivery
-- Source: DataLemur
-- Link: https://datalemur.com/questions/sql-swapped-food-delivery
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: case
-- Note: Group ids into consecutive pairs with ROUND(id/2), then CASE swaps odd and even ids in full pairs and leaves a lone last id as is.

WITH q AS
(
    SELECT order_id,
    ROUND(order_id/2::DECIMAL,0) AS grp,
    COUNT(order_id) OVER(PARTITION BY ROUND(order_id/2::DECIMAL,0)) AS total,
    item
    FROM orders
    ORDER BY grp,
    order_id DESC
)
SELECT CASE WHEN MOD(order_id,2)=0 AND total = 2 THEN order_id-1
  WHEN MOD(order_id,2)=1 AND total =2 THEN order_id+1
  ELSE order_id END AS corrected_order_id,
  item
FROM q;

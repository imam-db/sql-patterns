-- Title: Compressed Mode
-- Source: DataLemur
-- Link: https://datalemur.com/questions/alibaba-compressed-mode
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: ranking
-- Note: RANK the rows by frequency in descending order in a CTE, then keep the top-ranked value (ties all returned).

WITH order_ranking AS
(
  SELECT * ,
    RANK() OVER(ORDER BY order_occurrences DESC) AS ranking
  FROM items_per_order
)
SELECT item_count
FROM order_ranking
WHERE ranking = 1;

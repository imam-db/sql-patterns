-- Title: Product Sales Analysis III
-- Source: LeetCode 1070
-- Link: https://leetcode.com/problems/product-sales-analysis-iii/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: aggregation, cte
-- Note: Compute each product first year with MIN in a CTE, then join back to Sales to fetch that year rows.

WITH minsale AS
(
    SELECT product_id,
        MIN(year) AS minyear
    FROM Sales
    GROUP BY product_id
)
SELECT s.product_id,
        s.year AS first_year,
        s.quantity,
        s.price
FROM Sales AS s
INNER JOIN minsale AS ms
ON s.product_id = ms.product_id
AND s.year = ms.minyear;

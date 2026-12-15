-- Title: Sales Analysis III
-- Source: LeetCode 1084
-- Link: https://leetcode.com/problems/sales-analysis-iii/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: anti-join
-- Note: Join products, keep sales within the date range, and exclude products with any sale outside it using NOT IN.

SELECT DISTINCT s.product_id,
    p.product_name
FROM Sales AS s
INNER JOIN Product AS p
ON s.product_id = p.product_id
WHERE s.sale_date BETWEEN '2019-01-01' AND '2019-03-31'
AND s.product_id NOT IN
(
SELECT s.product_id
FROM Sales AS s
WHERE s.sale_date NOT BETWEEN '2019-01-01' AND '2019-03-31'
);

-- Title: List the Products Ordered in a Period
-- Source: LeetCode 1327
-- Link: https://leetcode.com/problems/list-the-products-ordered-in-a-period/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: Join, filter by date range, GROUP BY product, and keep totals with HAVING SUM at least 100.

SELECT p.product_name,
    SUM(o.unit) AS unit
FROM Products AS p
INNER JOIN Orders AS o
ON p.product_id = o.product_id
WHERE o.order_date BETWEEN '2020-02-01' AND '2020-02-29'
GROUP BY p.product_name
HAVING SUM(o.unit) >= 100;

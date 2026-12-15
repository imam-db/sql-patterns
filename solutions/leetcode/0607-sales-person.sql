-- Title: Sales Person
-- Source: LeetCode 607
-- Link: https://leetcode.com/problems/sales-person/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: anti-join
-- Note: NOT IN excludes salespeople that appear in a subquery of orders joined to the target company.

SELECT name
FROM SalesPerson
WHERE sales_id NOT IN
(
    SELECT sales_id
    FROM Orders AS o
    INNER JOIN Company AS c
    ON o.com_id = c.com_id
    WHERE c.name = 'RED'
);

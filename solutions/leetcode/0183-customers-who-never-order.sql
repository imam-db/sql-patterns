-- Title: Customers Who Never Order
-- Source: LeetCode 183
-- Link: https://leetcode.com/problems/customers-who-never-order/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: anti-join
-- Note: NOT EXISTS keeps customers that have no matching row in the orders table.

SELECT c.name AS Customers
FROM Customers AS c
WHERE NOT EXISTS
(
    SELECT 1
    FROM Orders AS o
    WHERE o.customerId = c.id
);

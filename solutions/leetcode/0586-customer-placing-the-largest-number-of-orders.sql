-- Title: Customer Placing the Largest Number of Orders
-- Source: LeetCode 586
-- Link: https://leetcode.com/problems/customer-placing-the-largest-number-of-orders/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: GROUP BY customer, ORDER BY the order count descending, and LIMIT 1 (ties are not handled).

SELECT o.customer_number
FROM Orders AS o
GROUP BY o.customer_number
ORDER BY COUNT(o.order_number) DESC
LIMIT 1;

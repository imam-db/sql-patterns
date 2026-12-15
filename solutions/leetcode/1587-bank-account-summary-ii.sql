-- Title: Bank Account Summary II
-- Source: LeetCode 1587
-- Link: https://leetcode.com/problems/bank-account-summary-ii/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: JOIN, GROUP BY account, and keep accounts with HAVING SUM above a threshold.

SELECT u.name,
    SUM(amount) AS balance
FROM Users AS u
INNER JOIN Transactions AS t
ON u.account = t.account
GROUP BY u.account
HAVING SUM(amount) > 10000;

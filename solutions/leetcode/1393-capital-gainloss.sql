-- Title: Capital Gain/Loss
-- Source: LeetCode 1393
-- Link: https://leetcode.com/problems/capital-gainloss/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: aggregation, case
-- Note: GROUP BY stock and SUM a CASE that negates buy prices so the total is net gain or loss.

SELECT stock_name,
    SUM(CASE WHEN operation = 'Buy' THEN price * -1 ELSE price END) AS capital_gain_loss
FROM Stocks
GROUP BY stock_name;

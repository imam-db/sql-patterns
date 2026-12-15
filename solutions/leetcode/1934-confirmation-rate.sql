-- Title: Confirmation Rate
-- Source: LeetCode 1934
-- Link: https://leetcode.com/problems/confirmation-rate/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: aggregation, case
-- Note: LEFT JOIN signups to confirmations, GROUP BY user, and average a CASE flag so users with no rows get 0.

SELECT s.user_id,
    ROUND(AVG(CASE WHEN action = 'confirmed' THEN 1 ELSE 0 END),2) AS confirmation_rate
FROM Signups AS s
LEFT JOIN Confirmations AS c
ON s.user_id = c.user_id
GROUP BY s.user_id;

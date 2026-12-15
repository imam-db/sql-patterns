-- Title: The Latest Login in 2020
-- Source: LeetCode 1890
-- Link: https://leetcode.com/problems/the-latest-login-in-2020/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: Filter to the year with BETWEEN, then GROUP BY user and take MAX of the timestamp.

SELECT user_id,
    MAX(time_stamp) AS last_stamp
FROM Logins
WHERE time_stamp BETWEEN '2020-01-01 00:00:00' AND '2020-12-31 23:59:59'
GROUP BY user_id;

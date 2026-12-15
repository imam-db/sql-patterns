-- Title: Percentage of Users Attended a Contest
-- Source: LeetCode 1633
-- Link: https://leetcode.com/problems/percentage-of-users-attended-a-contest/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: GROUP BY contest, divide registrants by a scalar subquery count of all users, and sort by the percentage.

SELECT contest_id,
    ROUND(COUNT(user_id) / (SELECT COUNT(1) FROM Users) * 100, 2) AS percentage
FROM Register
GROUP BY contest_id
ORDER BY percentage DESC, contest_id;

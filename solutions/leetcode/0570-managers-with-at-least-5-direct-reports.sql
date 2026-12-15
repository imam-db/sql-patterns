-- Title: Managers with at Least 5 Direct Reports
-- Source: LeetCode 570
-- Link: https://leetcode.com/problems/managers-with-at-least-5-direct-reports/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: aggregation, self-join
-- Note: Self-join employees to their manager, GROUP BY the manager, and keep those with HAVING COUNT of at least 5.

SELECT e2.name
FROM Employee AS e1
INNER JOIN Employee AS e2
    ON e1.managerId = e2.id
GROUP BY e2.id
HAVING COUNT(DISTINCT e1.id) >= 5;

-- Title: Employees With Missing Information
-- Source: LeetCode 1965
-- Link: https://leetcode.com/problems/employees-with-missing-information/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: anti-join, strings-sets
-- Note: Use NOT IN in both directions to find ids missing from either table, combined with UNION and sorted.

WITH cte AS
(
SELECT e.employee_id
FROM Employees AS e
WHERE e.employee_id NOT IN
(
    SELECT s.employee_id
    FROM Salaries AS s
)
UNION
SELECT s.employee_id
FROM Salaries AS s
WHERE s.employee_id NOT IN
(
    SELECT e.employee_id
    FROM Employees AS e
)
)
SELECT employee_id
FROM cte
ORDER BY employee_id;

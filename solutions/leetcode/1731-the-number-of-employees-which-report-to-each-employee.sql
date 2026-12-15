-- Title: The Number of Employees Which Report to Each Employee
-- Source: LeetCode 1731
-- Link: https://leetcode.com/problems/the-number-of-employees-which-report-to-each-employee/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation, self-join
-- Note: Self-join employees to their manager, GROUP BY manager, and use COUNT with a rounded AVG of age.

SELECT e2.employee_id,
    e2.name,
    COUNT(e1.employee_id) AS reports_count,
    ROUND(AVG(e1.age),0) AS average_age
FROM Employees AS e1
INNER JOIN Employees AS e2
ON e1.reports_to = e2.employee_id
GROUP BY e2.employee_id
ORDER BY e2.employee_id;

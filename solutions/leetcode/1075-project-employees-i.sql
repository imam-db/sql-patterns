-- Title: Project Employees I
-- Source: LeetCode 1075
-- Link: https://leetcode.com/problems/project-employees-i/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: JOIN to employees, GROUP BY project, and take a rounded AVG of years.

SELECT p.project_id,
    ROUND(AVG(experience_years),2) AS average_years
FROM Project AS p
INNER JOIN Employee AS e
ON p.employee_id = e.employee_id
GROUP BY p.project_id;

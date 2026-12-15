-- Title: Primary Department for Each Employee
-- Source: LeetCode 1789
-- Link: https://leetcode.com/problems/primary-department-for-each-employee/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation, strings-sets
-- Note: UNION combines employees with only one department (GROUP BY and HAVING) and rows flagged primary.

SELECT employee_id,
    department_id
FROM Employee
GROUP BY employee_id
HAVING COUNT(employee_id) = 1
UNION
SELECT employee_id,
    department_id
FROM Employee
WHERE primary_flag = 'Y';

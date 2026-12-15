-- Title: Employees Whose Manager Left the Company
-- Source: LeetCode 1978
-- Link: https://leetcode.com/problems/employees-whose-manager-left-the-company/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: anti-join
-- Note: NOT IN on the manager id keeps employees whose manager no longer exists in the table, filtered by a salary condition.

SELECT e.employee_Id
FROM Employees AS e
WHERE e.salary < 30000
AND e.manager_id NOT IN
(
    SELECT e2.employee_id
    FROM Employees AS e2
)
ORDER BY employee_id;

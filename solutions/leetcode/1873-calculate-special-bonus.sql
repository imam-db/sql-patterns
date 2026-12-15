-- Title: Calculate Special Bonus
-- Source: LeetCode 1873
-- Link: https://leetcode.com/problems/calculate-special-bonus/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: case
-- Note: CASE returns the salary when the id is odd and the name does not start with M, else 0.

SELECT employee_id,
    CASE WHEN employee_id % 2 = 1 AND LEFT(name,1) <> 'M' THEN salary
        ELSE 0 END AS bonus
FROM Employees
ORDER BY employee_id;

-- Title: Employee Bonus
-- Source: LeetCode 577
-- Link: https://leetcode.com/problems/employee-bonus/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: anti-join
-- Note: LEFT JOIN the bonus table and keep rows with a small bonus or no matching bonus row (NULL check).

SELECT e.name,
       b.bonus
FROM Employee AS e
LEFT JOIN Bonus AS b
    ON e.empId = b.empId
WHERE b.bonus < 1000 OR b.bonus IS NULL;

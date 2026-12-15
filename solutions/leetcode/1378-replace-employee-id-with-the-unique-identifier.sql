-- Title: Replace Employee ID With The Unique Identifier
-- Source: LeetCode 1378
-- Link: https://leetcode.com/problems/replace-employee-id-with-the-unique-identifier/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: warm-up
-- Note: LEFT JOIN keeps every employee even when no mapped identifier exists.

SELECT euni.unique_id,
    e.name
FROM Employees AS e
LEFT JOIN EmployeeUNI AS euni
ON e.id = euni.id;

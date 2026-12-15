-- Title: Classes More Than 5 Students
-- Source: LeetCode 596
-- Link: https://leetcode.com/problems/classes-more-than-5-students/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: GROUP BY class and keep groups with HAVING COUNT(DISTINCT student) at least 5.

SELECT class
FROM Courses AS c
GROUP BY class
HAVING COUNT(DISTINCT student) >= 5;

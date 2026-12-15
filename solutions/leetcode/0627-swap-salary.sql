-- Title: Swap Salary
-- Source: LeetCode 627
-- Link: https://leetcode.com/problems/swap-salary/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: case
-- Note: UPDATE with a CASE expression flips one value to the other in a single statement.

UPDATE Salary
SET sex = (CASE WHEN sex = 'm' THEN 'f' ELSE 'm' END);

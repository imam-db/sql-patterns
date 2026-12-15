-- Title: Triangle Judgement
-- Source: LeetCode 610
-- Link: https://leetcode.com/problems/triangle-judgement/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: case
-- Note: CASE applies the three triangle-inequality checks and labels each row Yes or No.

SELECT x,
    y,
    z,
    CASE WHEN x+y > z AND x+z > y AND y+z > x THEN "Yes" ELSE "No" END AS triangle
FROM Triangle;

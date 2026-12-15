-- Title: Consecutive Numbers
-- Source: LeetCode 180
-- Link: https://leetcode.com/problems/consecutive-numbers/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: offset
-- Note: Compare each value with the next two rows using LEAD, keep values equal to both, then DISTINCT them (the CASE and CTE are unneeded).

WITH src as
(
SELECT CASE WHEN t.num = LEAD(t.num) OVER(ORDER BY id)
    AND t.num = LEAD(t.num,2) OVER(ORDER BY id)
    THEN t.num
    ELSE NULL END as ConsecutiveNums
FROM Logs t
)
SELECT DISTINCT src.ConsecutiveNums
FROM src
WHERE src.ConsecutiveNums IS NOT NULL;

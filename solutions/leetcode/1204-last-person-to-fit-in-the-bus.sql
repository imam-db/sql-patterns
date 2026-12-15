-- Title: Last Person to Fit in the Bus
-- Source: LeetCode 1204
-- Link: https://leetcode.com/problems/last-person-to-fit-in-the-bus/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: cte, running
-- Note: Compute a running total of weight with SUM OVER ordered by turn, then take the last row within the limit using ORDER BY DESC LIMIT 1.

WITH cte AS
(
    SELECT person_name,
        SUM(weight) OVER(ORDER BY turn) AS accumulative
    FROM Queue
)
SELECT person_name
FROM cte
WHERE accumulative <= 1000
ORDER BY accumulative DESC
LIMIT 1;

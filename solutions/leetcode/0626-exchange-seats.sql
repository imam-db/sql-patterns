-- Title: Exchange Seats
-- Source: LeetCode 626
-- Link: https://leetcode.com/problems/exchange-seats/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: case, offset
-- Note: CASE swaps each odd id with the next one using MOD, and LEAD ordered by id leaves a last odd seat in place.

SELECT
    CASE WHEN MOD(id, 2) = 1 AND LEAD(id) OVER(ORDER BY id) IS NOT NULL THEN id + 1
         WHEN MOD(id, 2) = 1 THEN id
         ELSE id - 1 END AS id,
    student
FROM Seat
ORDER BY id;

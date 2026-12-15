-- Title: Exchange Seats
-- Source: LeetCode 626
-- Link: https://leetcode.com/problems/exchange-seats/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: case, offset
-- Note: CASE swaps neighbouring ids using MOD and LEAD to detect the last odd row (bug risk: LEAD OVER() has no ORDER BY, so row order is not guaranteed).

SELECT
	CASE WHEN MOD(id,2) = 1 AND lead(id) OVER() IS NOT NULL THEN id+1
		WHEN MOD(id,2) = 1 AND lead(id) OVER() IS NULL THEN id
		WHEN MOD(id,2) = 0 THEN id-1 END AS id, student
FROM seat
ORDER BY id;

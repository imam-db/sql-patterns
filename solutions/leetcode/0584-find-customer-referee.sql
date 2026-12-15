-- Title: Find Customer Referee
-- Source: LeetCode 584
-- Link: https://leetcode.com/problems/find-customer-referee/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: warm-up
-- Note: Simple WHERE filter that also handles NULL explicitly, since a plain not-equal test drops NULL rows.

SELECT c.name
FROM Customer AS c
WHERE c.referee_id <> 2 OR referee_id IS NULL;

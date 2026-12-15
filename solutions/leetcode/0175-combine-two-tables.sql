-- Title: Combine Two Tables
-- Source: LeetCode 175
-- Link: https://leetcode.com/problems/combine-two-tables/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: warm-up
-- Note: LEFT JOIN keeps every row from the main table even when the lookup table has no match.

SELECT p.firstName,
        p.lastName,
        a.city,
        a.state
FROM Person AS p
LEFT JOIN Address AS a
ON p.personId = a.personId;

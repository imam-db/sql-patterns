-- Title: Big Countries
-- Source: LeetCode 595
-- Link: https://leetcode.com/problems/big-countries/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: warm-up
-- Note: Plain SELECT with an OR condition on two columns.

SELECT name,
    population,
    area
FROM World
WHERE area >= 3000000
    OR population >= 25000000;

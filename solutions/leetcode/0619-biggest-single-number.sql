-- Title: Biggest Single Number
-- Source: LeetCode 619
-- Link: https://leetcode.com/problems/biggest-single-number/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: GROUP BY the number, keep groups of size 1 with HAVING, take the max via ORDER BY DESC LIMIT 1 inside a scalar subquery so empty gives NULL.

SELECT
(
  SELECT num
  FROM MyNumbers
  GROUP BY num
  HAVING COUNT(num) = 1
  ORDER BY num DESC
  LIMIT 1
) num;

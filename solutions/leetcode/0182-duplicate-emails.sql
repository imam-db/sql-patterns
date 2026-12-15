-- Title: Duplicate Emails
-- Source: LeetCode 182
-- Link: https://leetcode.com/problems/duplicate-emails/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: GROUP BY the email and keep groups with HAVING COUNT greater than 1.

SELECT Email
FROM Person
GROUP BY Email
HAVING COUNT(email) > 1;

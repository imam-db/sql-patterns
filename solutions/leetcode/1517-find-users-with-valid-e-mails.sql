-- Title: Find Users With Valid E-Mails
-- Source: LeetCode 1517
-- Link: https://leetcode.com/problems/find-users-with-valid-e-mails/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: strings-sets
-- Note: REGEXP checks the allowed start character, allowed characters and domain, plus a second NOT REGEXP to exclude a stray character.

SELECT *
FROM Users
WHERE mail REGEXP '^[a-zA-Z][a-zA-Z0-9_.-]*@leetcode\\.com$' AND mail NOT REGEXP '\\?';

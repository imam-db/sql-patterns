-- Title: Fix Names in a Table
-- Source: LeetCode 1667
-- Link: https://leetcode.com/problems/fix-names-in-a-table/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: strings-sets
-- Note: Combine UPPER on the first character with LOWER on the rest via SUBSTR and CONCAT.

SELECT user_id,
    CONCAT(UPPER(SUBSTR(name,1,1)),LOWER(SUBSTR(name,2))) AS name
FROM Users
ORDER BY user_id;

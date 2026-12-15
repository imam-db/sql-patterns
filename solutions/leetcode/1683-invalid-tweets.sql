-- Title: Invalid Tweets
-- Source: LeetCode 1683
-- Link: https://leetcode.com/problems/invalid-tweets/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: strings-sets
-- Note: LENGTH in the WHERE clause filters by text size.

SELECT tweet_id
FROM Tweets
WHERE LENGTH(content) > 15;

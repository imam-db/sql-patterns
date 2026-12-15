-- Title: Find Followers Count
-- Source: LeetCode 1729
-- Link: https://leetcode.com/problems/find-followers-count/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: GROUP BY user and COUNT followers.

SELECT user_id,
    COUNT(follower_id) AS followers_count
FROM Followers
GROUP BY user_id
ORDER BY user_id;

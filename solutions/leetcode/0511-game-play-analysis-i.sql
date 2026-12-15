-- Title: Game Play Analysis I
-- Source: LeetCode 511
-- Link: https://leetcode.com/problems/game-play-analysis-i/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: GROUP BY the player and take MIN of the date to get the first login.

SELECT player_id,
    MIN(event_date) AS first_login
FROM Activity
GROUP BY player_id;

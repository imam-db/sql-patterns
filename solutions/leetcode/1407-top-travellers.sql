-- Title: Top Travellers
-- Source: LeetCode 1407
-- Link: https://leetcode.com/problems/top-travellers/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: LEFT JOIN users to rides, GROUP BY user, COALESCE the distance sum to 0, then sort by it descending.

SELECT u.name,
    COALESCE(SUM(r.distance),0) AS travelled_distance
FROM Users AS u
LEFT JOIN Rides AS r
ON u.id = r.user_id
GROUP BY u.id
ORDER BY SUM(r.distance) DESC,
    u.name;

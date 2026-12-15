-- Title: Actors and Directors Who Cooperated At Least Three Times
-- Source: LeetCode 1050
-- Link: https://leetcode.com/problems/actors-and-directors-who-cooperated-at-least-three-times/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: GROUP BY the pair and keep groups with HAVING COUNT(*) at least 3.

SELECT actor_id,
    director_id
FROM ActorDirector
GROUP BY actor_id,
    director_id
HAVING COUNT(*) >= 3;

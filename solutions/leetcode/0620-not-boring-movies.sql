-- Title: Not Boring Movies
-- Source: LeetCode 620
-- Link: https://leetcode.com/problems/not-boring-movies/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: warm-up
-- Note: Plain WHERE using MOD for odd ids and a not-equal text check, sorted by rating.

SELECT id,
  movie,
  description,
  rating
FROM Cinema
WHERE MOD(id, 2) = 1
  AND description != 'boring'
ORDER BY rating DESC;

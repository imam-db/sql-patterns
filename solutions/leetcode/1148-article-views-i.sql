-- Title: Article Views I
-- Source: LeetCode 1148
-- Link: https://leetcode.com/problems/article-views-i/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: warm-up
-- Note: Plain WHERE comparing two columns in the same row, with DISTINCT and ORDER BY.

SELECT DISTINCT v.author_id AS id
FROM Views AS v
WHERE v.author_id = v.viewer_id
ORDER BY id;

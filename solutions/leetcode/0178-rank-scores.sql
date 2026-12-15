-- Title: Rank Scores
-- Source: LeetCode 178
-- Link: https://leetcode.com/problems/rank-scores/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: ranking
-- Note: DENSE_RANK ordered by score descending gives tied scores the same rank with no gaps.

SELECT s.score,
    DENSE_RANK() OVER(ORDER BY s.score DESC) AS `rank`
FROM Scores AS s;

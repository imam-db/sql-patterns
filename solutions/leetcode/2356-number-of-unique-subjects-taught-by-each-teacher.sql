-- Title: Number of Unique Subjects Taught by Each Teacher
-- Source: LeetCode 2356
-- Link: https://leetcode.com/problems/number-of-unique-subjects-taught-by-each-teacher/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: GROUP BY teacher and COUNT(DISTINCT subject).

SELECT teacher_id,
    COUNT(DISTINCT subject_id) AS cnt
FROM Teacher
GROUP BY teacher_id;

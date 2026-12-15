-- Title: Queries Quality and Percentage
-- Source: LeetCode 1211
-- Link: https://leetcode.com/problems/queries-quality-and-percentage/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation, case
-- Note: GROUP BY query name, average rating over position, and average a CASE flag for poor ratings as a percentage.

SELECT query_name,
    ROUND(AVG(rating/position),2) AS quality,
    ROUND(AVG(CASE WHEN rating < 3 THEN 1 ELSE 0 END) * 100,2) AS poor_query_percentage
FROM Queries
GROUP BY query_name;

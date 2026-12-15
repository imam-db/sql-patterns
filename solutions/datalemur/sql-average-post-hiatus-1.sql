-- Title: Average Post Hiatus (Part 1)
-- Source: DataLemur
-- Link: https://datalemur.com/questions/sql-average-post-hiatus-1
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: aggregation, dates
-- Note: GROUP BY user with MAX minus MIN of post dates, extract the days, and filter to users with a positive gap.

SELECT user_id,
        EXTRACT(DAY FROM MAX(post_date)-MIN(post_date)) AS days_between
FROM posts
WHERE EXTRACT(YEAR FROM post_date) = '2021'
GROUP BY user_id
HAVING EXTRACT(DAY FROM MAX(post_date)-MIN(post_date)) > 0;

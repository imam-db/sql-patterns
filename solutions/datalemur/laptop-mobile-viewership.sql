-- Title: Laptop vs. Mobile Viewership
-- Source: DataLemur
-- Link: https://datalemur.com/questions/laptop-mobile-viewership
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: cte
-- Note: Two CTEs count laptop views and non-laptop views separately, then combine them into one row.

WITH laptop AS
(
SELECT COUNT(*) AS total
FROM viewership
WHERE device_type = 'laptop'
),
mobile AS
(
SELECT COUNT(*) AS total
FROM viewership
WHERE device_type IN ('phone', 'tablet')
)

SELECT total AS laptop_views, (SELECT total FROM mobile) AS mobile_views
FROM laptop;

-- Title: Average Review Ratings
-- Source: DataLemur
-- Link: https://datalemur.com/questions/sql-avg-review-ratings
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: aggregation, dates
-- Note: Extract the month from the date, GROUP BY month and product, and take the rounded AVG of stars.

SELECT EXTRACT(MONTH FROM submit_date) AS mth,
  product_id,
  ROUND(AVG(stars),2) AS avg_stars
FROM reviews
GROUP BY mth,
  product_id
ORDER BY mth , product_id;

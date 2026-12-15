-- Title: Median Google Search Frequency
-- Source: DataLemur
-- Link: https://datalemur.com/questions/median-search-freq
-- Difficulty: Hard
-- Dialect: PostgreSQL
-- Patterns: cte
-- Note: Expand each value into one row per user with generate_series, then take PERCENTILE_CONT(0.5) for the median.

WITH sf_series AS (
  SELECT searches, generate_series(1, num_users) AS n
  FROM search_frequency
)
SELECT PERCENTILE_CONT(0.5) WITHIN GROUP(ORDER BY searches) AS median
FROM sf_series;

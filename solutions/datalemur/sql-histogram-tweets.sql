-- Title: Histogram of Tweets
-- Source: DataLemur
-- Link: https://datalemur.com/questions/sql-histogram-tweets
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: aggregation, cte
-- Note: Count tweets per user in 2022 in a CTE, then group users by that count to build the histogram.

WITH tweets_per_user AS
(
  SELECT user_id,
    COUNT(tweet_id) AS tweet_count
  FROM tweets
  WHERE tweet_date >= '2022-01-01'
    AND tweet_date < '2023-01-01'
  GROUP BY user_id
)
SELECT tweet_count AS tweet_bucket,
  COUNT(user_id) AS users_num
FROM tweets_per_user
GROUP BY tweet_count
ORDER BY tweet_bucket;

-- Title: Tweets' Rolling Averages
-- Source: DataLemur
-- Link: https://datalemur.com/questions/rolling-average-tweets
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: aggregation, running
-- Note: Count tweets per user and day, then AVG over a three-row window (ROWS BETWEEN 2 PRECEDING AND CURRENT ROW).

WITH usertweet_day AS
(
  SELECT user_id,
    tweet_date,
    COUNT(tweet_id) AS total_tweet
  FROM tweets
  GROUP BY user_id,
    tweet_date
  ORDER BY user_id,
    tweet_date
)
SELECT user_id,
  tweet_date,
  ROUND(AVG(total_tweet) OVER(PARTITION BY user_id
                          ORDER BY tweet_date
                          ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2) AS rolling_avg_3d
FROM usertweet_day;

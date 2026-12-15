-- Title: Histogram of Tweets
-- Source: DataLemur
-- Link: https://datalemur.com/questions/sql-histogram-tweets
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: aggregation
-- Note: COUNT DISTINCT users per bucket (bug: buckets by the first digit of user_id, not by each user's tweet count).

WITH twt_bucket AS
(
SELECT user_id, LEFT(user_id::TEXT,1) AS left_1
FROM tweets
)
SELECT left_1 AS tweet_bucket,
    COUNT(DISTINCT user_id) AS users_num
FROM twt_bucket
GROUP BY left_1;

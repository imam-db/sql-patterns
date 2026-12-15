-- Title: Sending vs. Opening Snaps
-- Source: DataLemur
-- Link: https://datalemur.com/questions/time-spent-snaps
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: aggregation, case
-- Note: Conditional SUM(CASE) of send and open time per age bucket, then each share as a percentage of the total.

WITH agebucket_time AS
(
  SELECT ab.age_bucket,
    SUM(CASE WHEN a.activity_type = 'send' THEN time_spent ELSE 0 END) AS time_spent,
    SUM(CASE WHEN a.activity_type = 'open' THEN time_spent ELSE 0 END) AS time_open
  FROM activities AS a
  INNER JOIN age_breakdown AS ab
    ON a.user_id = ab.user_id
  GROUP BY ab.age_bucket
)
SELECT age_bucket,
  ROUND(time_spent / (time_spent+time_open) * 100,2) AS send_perc,
  ROUND(time_open / (time_spent+time_open) * 100,2) AS open_perc
FROM agebucket_time;

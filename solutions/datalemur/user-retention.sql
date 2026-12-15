-- Title: Active User Retention
-- Source: DataLemur
-- Link: https://datalemur.com/questions/user-retention
-- Difficulty: Hard
-- Dialect: PostgreSQL
-- Patterns: aggregation, offset, dates
-- Note: Distinct user-months, LAG ordered by month for the previous active month, keep users active in the month before, count for July 2022 (the month the task asks for).

WITH user_period AS
(
  SELECT DISTINCT user_id,
    DATE_TRUNC('month', event_date) AS ua_month
  FROM user_actions
),
user_prevmonth AS
(
  SELECT *,
    LAG(ua_month) OVER(PARTITION BY user_id ORDER BY ua_month) AS prev_month
  FROM user_period
)
SELECT EXTRACT(MONTH FROM ua_month) AS mth,
  COUNT(user_id) AS monthly_active_users
FROM user_prevmonth
WHERE ua_month = DATE '2022-07-01'
  AND prev_month = ua_month - INTERVAL '1 month'
GROUP BY ua_month;

-- Title: Active User Retention
-- Source: DataLemur
-- Link: https://datalemur.com/questions/user-retention
-- Difficulty: Hard
-- Dialect: PostgreSQL
-- Patterns: aggregation, offset, dates
-- Note: Distinct user-months, LAG for the previous active month, keep consecutive months, and count users for July (bug: LAG has no ORDER BY; month hardcoded).

WITH user_period
AS
(
  SELECT DISTINCT ua.user_id,
    EXTRACT(MONTH FROM ua.event_date) AS ua_month
  FROM user_actions AS ua
  ORDER BY ua.user_id, ua_month
),
user_prevmonth AS
(
  SELECT *,
    LAG(ua_month) OVER(PARTITION BY user_id) AS prev_month
  FROM user_period
),
user_retention AS
(
  SELECT user_id, ua_month
  FROM user_prevmonth
  WHERE ua_month - prev_month = 1
)
SELECT ua_month AS mth,
  COUNT(user_id) AS monthly_active_users
FROM user_retention
WHERE ua_month = 7
GROUP BY ua_month;

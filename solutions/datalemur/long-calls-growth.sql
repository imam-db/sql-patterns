-- Title: Patient Support Analysis (Part 4)
-- Source: DataLemur
-- Link: https://datalemur.com/questions/long-calls-growth
-- Difficulty: Hard
-- Dialect: PostgreSQL
-- Patterns: aggregation, offset, dates
-- Note: Count calls over 300 seconds per month, LAG ordered by year and month for last month's count, then the growth percentage.

WITH cte AS
(
  SELECT EXTRACT(YEAR FROM call_received) AS yr,
    EXTRACT(MONTH FROM call_received) AS mth,
    COUNT(policy_holder_id) AS total
  FROM callers
  WHERE call_duration_secs > 300
  GROUP BY EXTRACT(YEAR FROM call_received),
    EXTRACT(MONTH FROM call_received)
),
next_cte AS
(
  SELECT yr,
    mth,
    total AS currentval,
    LAG(total) OVER(ORDER BY yr, mth) AS prevval
  FROM cte
)
SELECT yr,
  mth,
  ROUND((currentval - prevval)::DECIMAL / prevval * 100, 1) AS pct
FROM next_cte
ORDER BY yr, mth;

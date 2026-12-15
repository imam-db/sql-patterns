-- Title: Patient Support Analysis (Part 4)
-- Source: DataLemur
-- Link: https://datalemur.com/questions/long-calls-growth
-- Difficulty: Hard
-- Dialect: PostgreSQL
-- Patterns: aggregation, offset, dates
-- Note: Count long calls per year and month, then use LAG for last month's count and compute growth (bug: LAG has no ORDER BY, so row order is not guaranteed).

WITH cte AS
(
  SELECT to_char(call_received, 'YYYY') AS yr,
    EXTRACT(MONTH FROM call_received) AS mth,
    COUNT(policy_holder_id) AS total
  FROM callers
  WHERE call_duration_secs >= 300
  GROUP BY to_char(call_received, 'YYYY'),
    EXTRACT(MONTH FROM call_received)
  ORDER BY yr, mth
),
next_cte AS
(
  SELECT yr,
    mth,
    total AS currentval,
    LAG(total) OVER() AS prevval
  FROM cte
)
SELECT yr,
  mth,
  ROUND((currentval-prevval)::DECIMAL/prevval * 100,1) AS pct
FROM next_cte;

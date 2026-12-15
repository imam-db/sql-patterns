-- Title: Patient Support Analysis (Part 3)
-- Source: DataLemur
-- Link: https://datalemur.com/questions/patient-call-history
-- Difficulty: Hard
-- Dialect: PostgreSQL
-- Patterns: offset, dates
-- Note: LEAD gives each caller's next call time; keep calls within seven days and count distinct policy holders.

WITH cte AS
(
SELECT policy_holder_id,
  call_received,
  LEAD(call_received) OVER (PARTITION BY policy_holder_id ORDER BY call_received ASC) AS next_call
FROM callers
)

SELECT COUNT(DISTINCT policy_holder_id) AS patient_count
FROM cte
WHERE EXTRACT(epoch FROM next_call-call_received) <= 7*3600*24;

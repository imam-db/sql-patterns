-- Title: Patient Support Analysis (Part 1)
-- Source: DataLemur
-- Link: https://datalemur.com/questions/frequent-callers
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: aggregation
-- Note: Count cases per policy holder with GROUP BY and HAVING, then count how many holders pass the threshold.

WITH user_cases
AS
(
SELECT policy_holder_id,
  COUNT(case_id) AS total_cases
FROM callers
GROUP BY policy_holder_id
HAVING COUNT(case_id) >= 3
)
SELECT COUNT(policy_holder_id) AS member_count
FROM user_cases;

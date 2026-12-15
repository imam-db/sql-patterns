-- Title: Patient Support Analysis (Part 2)
-- Source: DataLemur
-- Link: https://datalemur.com/questions/uncategorized-calls-percentage
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: case
-- Note: SUM(CASE) counts calls with blank, n/a or NULL category; divide by all calls as a percentage.

SELECT ROUND(SUM(CASE WHEN c.call_category IN ('','n/a') OR c.call_category IS NULL THEN 1 ELSE 0 END)::DECIMAL
              / COUNT(policy_holder_id) * 100,1) AS uncategorize_call_pct
FROM callers AS c;

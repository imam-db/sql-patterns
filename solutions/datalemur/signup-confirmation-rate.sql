-- Title: Signup Activation Rate
-- Source: DataLemur
-- Link: https://datalemur.com/questions/signup-confirmation-rate
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: case
-- Note: SUM(CASE) counts confirmed signups; divide by total rows after casting to decimal.

SELECT ROUND(SUM(CASE WHEN t.signup_action = 'Confirmed' THEN 1 ELSE 0 END)::DECIMAL /
  COUNT(e.email_id),2) AS confirm_rate
FROM emails AS e
INNER JOIN texts AS t
  ON e.email_id = t.email_id;

-- Title: Second Day Confirmation
-- Source: DataLemur
-- Link: https://datalemur.com/questions/second-day-confirmation
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: warm-up
-- Note: Join emails to texts and filter on a date difference of one day plus the confirmed action.

SELECT e.user_id
FROM emails AS e
INNER JOIN texts AS t
  ON e.email_id = t.email_id
WHERE t.action_date::DATE - e.signup_date::DATE + 1 = 2 AND
  signup_action = 'Confirmed';

-- Title: User's Third Transaction
-- Source: DataLemur
-- Link: https://datalemur.com/questions/sql-third-transaction
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: ranking
-- Note: RANK each user's transactions by date, then keep the row ranked third.

WITH transaction_order AS
(
SELECT *,
  RANK() OVER(PARTITION BY user_id ORDER BY user_id, transaction_date, spend DESC) AS ranking
FROM transactions
)
SELECT user_id, spend, transaction_date
FROM transaction_order
WHERE ranking = 3;

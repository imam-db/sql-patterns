-- Title: Repeated Payments
-- Source: DataLemur
-- Link: https://datalemur.com/questions/repeated-payments
-- Difficulty: Hard
-- Dialect: PostgreSQL
-- Patterns: offset, dates
-- Note: LAG ordered by time finds the previous payment with the same merchant, card and amount, then count gaps of at most 10 minutes.

WITH cte AS
(
  SELECT *,
    LAG(transaction_timestamp) OVER(
      PARTITION BY merchant_id, credit_card_id, amount
      ORDER BY transaction_timestamp) AS time_lag
  FROM transactions
),
cte2 AS
(
  SELECT *,
    EXTRACT(EPOCH FROM (transaction_timestamp - time_lag)) AS diff_sec
  FROM cte
), cte_final AS
(
  SELECT *,
    CASE WHEN diff_sec <= 60*10 THEN 1 ELSE 0 END AS under_10_minutes
  FROM cte2
)
SELECT SUM(under_10_minutes) AS payment_count
FROM cte_final;

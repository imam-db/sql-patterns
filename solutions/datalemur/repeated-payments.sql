-- Title: Repeated Payments
-- Source: DataLemur
-- Link: https://datalemur.com/questions/repeated-payments
-- Difficulty: Hard
-- Dialect: PostgreSQL
-- Patterns: offset, dates
-- Note: LAG finds the previous matching payment, EXTRACT(EPOCH) gives the gap in seconds, and a CASE flag counts gaps within 10 minutes (bug: LAG has no ORDER BY, so ordering is not guaranteed).

WITH cte AS
(
  SELECT * ,
    LAG(transaction_timestamp) OVER(PARTITION BY merchant_id, credit_card_id, amount) AS time_lag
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

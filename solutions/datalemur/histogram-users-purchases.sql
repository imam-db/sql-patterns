-- Title: Histogram of Users and Purchases
-- Source: DataLemur
-- Link: https://datalemur.com/questions/histogram-users-purchases
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: aggregation, cte
-- Note: A window MAX finds each user's latest date; keep rows on that date and COUNT DISTINCT products per user.

WITH user_last AS
(
SELECT user_id,
        product_id,
        transaction_date,
        MAX(transaction_date) OVER(PARTITION BY user_id ORDER BY transaction_date DESC) AS last_date
FROM user_transactions
)

SELECT transaction_date,
        user_id,
        COUNT(DISTINCT product_id) AS purchase_count
FROM user_last
WHERE transaction_date = last_date
GROUP BY transaction_date,
        user_id;

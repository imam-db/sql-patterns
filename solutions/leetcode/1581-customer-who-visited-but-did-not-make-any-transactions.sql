-- Title: Customer Who Visited but Did Not Make Any Transactions
-- Source: LeetCode 1581
-- Link: https://leetcode.com/problems/customer-who-visited-but-did-not-make-any-transactions/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation, anti-join
-- Note: LEFT JOIN visits to transactions, flag visits without a match with CASE in a CTE, then SUM flags per customer (trailing commented-out lines remain).

WITH cte AS
(
    SELECT DISTINCT v.customer_id,
        v.visit_id,
        CASE WHEN t.transaction_id IS NULL THEN 1 ELSE 0 END AS num_notrans
    FROM Visits AS v
    LEFT JOIN Transactions AS t
    ON v.visit_id = t.visit_id
)
SELECT customer_id,
    SUM(num_notrans) AS count_no_trans
FROM cte
WHERE num_notrans = 1
GROUP BY customer_id

-- WHERE v.customer_id = 54
-- GROUP BY v.customer_id;

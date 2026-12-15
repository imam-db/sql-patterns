-- Title: Monthly Transactions I
-- Source: LeetCode 1193
-- Link: https://leetcode.com/problems/monthly-transactions-i/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: aggregation, case, dates
-- Note: GROUP BY month (DATE_FORMAT) and country, with plain counts and sums plus conditional SUM(CASE) for approved rows.

SELECT DATE_FORMAT(trans_date,'%Y-%m') AS month,
    country,
    COUNT(*) AS trans_count,
    SUM(CASE WHEN state = 'approved' THEN 1 ELSE 0 END) AS approved_count,
    SUM(amount) AS trans_total_amount,
    SUM(CASE WHEN state = 'approved' THEN amount ELSE 0 END) AS approved_total_amount
FROM Transactions
GROUP BY DATE_FORMAT(trans_date,'%Y-%m'),
    country;

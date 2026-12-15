-- Title: Count Salary Categories
-- Source: LeetCode 1907
-- Link: https://leetcode.com/problems/count-salary-categories/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: strings-sets
-- Note: Three counts for fixed income ranges stacked with UNION, each labelled with a literal category name.

SELECT "Low Salary" AS category,
    COUNT(account_id) AS accounts_count
FROM Accounts
WHERE income < 20000
UNION
SELECT "Average Salary" AS category,
    COUNT(account_id) AS accounts_count
FROM Accounts
WHERE income BETWEEN 20000 AND 50000
UNION
SELECT "High Salary" AS category,
    COUNT(account_id) AS accounts_count
FROM Accounts
WHERE income > 50000;

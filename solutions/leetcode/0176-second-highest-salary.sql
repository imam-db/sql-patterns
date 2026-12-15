-- Title: Second Highest Salary
-- Source: LeetCode 176
-- Link: https://leetcode.com/problems/second-highest-salary/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: cte, ranking
-- Note: Dedupe salaries with GROUP BY, number them descending with ROW_NUMBER, then pick rank 2 in a scalar subquery so a missing row gives NULL.

WITH distinct_salary AS
(
        SELECT Salary,
                ROW_NUMBER() OVER(ORDER BY Salary DESC) AS ranking_salary
        FROM Employee
        GROUP BY Salary
)
SELECT
(
SELECT Salary AS SecondHighestSalary
FROM distinct_salary
WHERE ranking_salary = 2
) AS SecondHighestSalary;

-- Title: Second Highest Salary
-- Source: DataLemur
-- Link: https://datalemur.com/questions/sql-second-highest-salary
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: ranking
-- Note: RANK salaries in descending order in a CTE and select the row ranked second.

WITH query AS
(
    SELECT *,
    RANK() OVER(ORDER BY salary DESC) AS ranking
    FROM employee
)
SELECT salary AS second_highest_salary
FROM query
WHERE ranking = 2
;

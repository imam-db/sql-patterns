-- Title: Top Three Salaries
-- Source: DataLemur
-- Link: https://datalemur.com/questions/sql-top-three-salaries
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: ranking
-- Note: Join employees to departments, DENSE_RANK salaries within each department, and keep ranks one to three.

WITH query AS
(
    SELECT d.department_name,
    e.name,
    e.salary,
    DENSE_RANK() OVER(PARTITION BY d.department_name ORDER BY salary DESC) AS ranking_salary
    FROM employee AS e
    INNER JOIN department AS d
    ON e.department_id = d.department_id
)
SELECT department_name,
  name,
  salary
FROM query
WHERE ranking_salary <= 3;

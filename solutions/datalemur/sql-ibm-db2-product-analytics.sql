-- Title: IBM db2 Product Analytics
-- Source: DataLemur
-- Link: https://datalemur.com/questions/sql-ibm-db2-product-analytics
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: aggregation, cte
-- Note: LEFT JOIN employees to their quarter's queries to keep zero-query employees, count unique queries each, then count employees per total.

WITH emp AS
(
SELECT employee_id
FROM employees
),
query_q3 AS
(
SELECT *
FROM queries
WHERE query_starttime BETWEEN '2023-07-01 00:00:00' AND '2023-09-30 23:59:59'
),
final AS
(
SELECT emp.employee_id,
  COUNT(DISTINCT q.query_id) AS unique_queries
FROM emp
LEFT JOIN query_q3 AS q
  ON emp.employee_id = q.employee_id
GROUP BY emp.employee_id
)
SELECT unique_queries,
  COUNT(employee_id) AS employee_count
FROM final
GROUP BY unique_queries
ORDER BY unique_queries;

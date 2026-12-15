-- Title: Well Paid Employees
-- Source: DataLemur
-- Link: https://datalemur.com/questions/sql-well-paid-employees
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: self-join
-- Note: Self-join employee to itself through manager_id and keep employees who earn more than their manager.

SELECT e.employee_id,
  e.name
FROM employee AS e
INNER JOIN employee AS m
    ON e.manager_id = m.employee_id
WHERE e.salary > m.salary;

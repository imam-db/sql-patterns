-- Title: Department vs. Company Salary
-- Source: DataLemur
-- Link: https://datalemur.com/questions/sql-department-company-salary-comparison
-- Difficulty: Hard
-- Dialect: PostgreSQL
-- Patterns: case, cte
-- Note: CTEs compute the company and department average pay for one month; CASE labels each department higher, lower or same.

WITH company AS
(
    SELECT TO_CHAR(payment_date,'MM-YYYY') AS payment_date,
        AVG(amount) AS avg_salary
    FROM salary
    WHERE TO_CHAR(payment_date,'MM-YYYY') = '03-2024'
    GROUP BY payment_date
),
department AS
(
    SELECT e.department_id,
        TO_CHAR(s.payment_date,'MM-YYYY') AS payment_date,
        AVG(amount) AS avg_salary
    FROM salary AS s
    INNER JOIN employee AS e
        ON s.employee_id = e.employee_id
    WHERE TO_CHAR(s.payment_date,'MM-YYYY') = '03-2024'
    GROUP BY e.department_id,
        TO_CHAR(s.payment_date,'MM-YYYY')
)
SELECT d.department_id,
  d.payment_date,
  CASE WHEN d.avg_salary > c.avg_salary THEN 'higher'
    WHEN d.avg_salary < c.avg_salary THEN 'lower'
    ELSE 'same' END AS comparison
FROM department AS d
JOIN company AS c
    ON d.payment_date = c.payment_date;

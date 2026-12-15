-- Title: Department Highest Salary
-- Source: LeetCode 184
-- Link: https://leetcode.com/problems/department-highest-salary/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: cte, ranking
-- Note: Rank salaries within each department using RANK so ties all keep rank 1, then filter to rank 1 in the outer query.

WITH cte AS
(
    SELECT d.name AS Department,
        e.name AS Employee,
        e.salary AS Salary,
        RANK() OVER(PARTITION BY e.departmentId ORDER BY e.salary DESC) AS rank_salary
    FROM Employee AS e
    INNER JOIN Department AS d
    ON e.departmentId = d.id
)
SELECT Department,
    Employee,
    Salary
FROM cte
WHERE rank_salary = 1;

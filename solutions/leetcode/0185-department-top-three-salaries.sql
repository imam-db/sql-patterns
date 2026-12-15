-- Title: Department Top Three Salaries
-- Source: LeetCode 185
-- Link: https://leetcode.com/problems/department-top-three-salaries/
-- Difficulty: Hard
-- Dialect: MySQL
-- Patterns: cte, ranking
-- Note: Number distinct salaries per department with ROW_NUMBER in a derived table, keep numbers 1-3, and join back to get employee names.

SELECT d.Name AS Department,
    e.Name AS Employee,
    emp.Salary
FROM
(
    SELECT DepartmentId,
            Salary,
            ROW_NUMBER() OVER(PARTITION BY DepartmentId ORDER BY Salary DESC) AS maxsalary
    FROM Employee AS e
    GROUP BY DepartmentId, Salary
) AS emp
INNER JOIN Employee AS e
    ON e.DepartmentId = emp.DepartmentId
    AND e.Salary = emp.Salary
INNER JOIN Department AS d
    ON d.Id = emp.DepartmentId
WHERE emp.maxsalary BETWEEN 1 AND 3;

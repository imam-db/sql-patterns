-- Title: Employees Earning More Than Their Managers
-- Source: LeetCode 181
-- Link: https://leetcode.com/problems/employees-earning-more-than-their-managers/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: self-join
-- Note: Join the table to itself on the manager id and keep rows whose salary exceeds the manager row salary.

SELECT e1.Name AS Employee
FROM Employee AS e1
INNER JOIN Employee AS e2
ON e1.ManagerId = e2.Id
WHERE e1.Salary > e2.Salary;

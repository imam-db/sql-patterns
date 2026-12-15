-- Title: Find Total Time Spent by Each Employee
-- Source: LeetCode 1741
-- Link: https://leetcode.com/problems/find-total-time-spent-by-each-employee/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: GROUP BY day and employee and SUM the out-minus-in time difference.

SELECT event_day AS day,
    emp_id,
    SUM(out_time-in_time) AS total_time
FROM Employees
GROUP BY event_day, emp_id;

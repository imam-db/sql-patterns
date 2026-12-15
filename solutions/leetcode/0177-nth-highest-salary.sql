-- Title: Nth Highest Salary
-- Source: LeetCode 177
-- Link: https://leetcode.com/problems/nth-highest-salary/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: cte, ranking
-- Note: Take distinct salaries in a CTE, number them descending with ROW_NUMBER, and return the one whose number equals N.

CREATE FUNCTION getNthHighestSalary(N INT) RETURNS INT
BEGIN
  RETURN (
      WITH distinct_salary AS
      (
        SELECT DISTINCT e.salary
        FROM Employee AS e
      ),
      final_query AS
      (
        SELECT salary,
              ROW_NUMBER() OVER(ORDER BY salary DESC) AS number_salary
        FROM distinct_salary
      )
      SELECT salary
      FROM final_query
      WHERE number_salary = N

  );
END;

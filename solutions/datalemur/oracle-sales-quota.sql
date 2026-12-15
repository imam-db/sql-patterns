-- Title: Who Made Quota?
-- Source: DataLemur
-- Link: https://datalemur.com/questions/oracle-sales-quota
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: aggregation, case
-- Note: Sum deals per employee in a CTE, join to quotas, and label each employee with CASE.

WITH qdeals AS
(
SELECT employee_id,
  SUM(deal_size) AS deal_size
FROM deals
GROUP BY employee_id
)
SELECT d.employee_id,
  CASE WHEN d.deal_size > sq.quota THEN 'yes' else 'no' END AS made_quota
FROM qdeals AS d
INNER JOIN sales_quotas AS sq
ON d.employee_id = sq.employee_id
ORDER BY employee_id;

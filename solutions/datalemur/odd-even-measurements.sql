-- Title: Odd and Even Measurements
-- Source: DataLemur
-- Link: https://datalemur.com/questions/odd-even-measurements
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: case, ranking
-- Note: Number readings per day with ROW_NUMBER, then SUM(CASE) on odd or even position to pivot into two columns.

WITH measurements_order AS
(
  SELECT *,
    ROW_NUMBER() OVER(PARTITION BY measurement_time::DATE
                      ORDER BY measurement_time) AS rownum
  FROM measurements
  ORDER BY measurement_time
)
SELECT mo.measurement_time::DATE AS measurement_day,
  SUM(CASE WHEN mo.rownum % 2 = 1 THEN mo.measurement_value END)  AS odd_sum,
  SUM(CASE WHEN mo.rownum % 2 = 0 THEN mo.measurement_value END)  AS even_sum
FROM measurements_order AS mo
GROUP BY measurement_time::DATE
ORDER BY measurement_time::DATE;

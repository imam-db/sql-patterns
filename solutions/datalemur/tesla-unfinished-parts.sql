-- Title: Unfinished Parts
-- Source: DataLemur
-- Link: https://datalemur.com/questions/tesla-unfinished-parts
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: warm-up
-- Note: Filter parts_assembly to rows where finish_date IS NULL.

SELECT part,
  assembly_step
FROM parts_assembly
WHERE finish_date IS NULL;

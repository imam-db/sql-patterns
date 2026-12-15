-- Title: Fill Missing Client Data
-- Source: DataLemur
-- Link: https://datalemur.com/questions/fill-missing-product
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: cte, offset
-- Note: A running COUNT of non-null values forms group ids, then FIRST_VALUE per group fills each gap forward.

WITH products_category
AS
(
	SELECT product_id,
		category,
		"name",
		COUNT(category) OVER(ORDER BY product_id) AS group_category
	FROM public.products
)
SELECT *,
	FIRST_VALUE(category) OVER(PARTITION BY group_category) AS new_category
FROM products_category;

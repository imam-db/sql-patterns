-- Title: Customers Who Bought All Products
-- Source: LeetCode 1045
-- Link: https://leetcode.com/problems/customers-who-bought-all-products/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: GROUP BY customer and compare COUNT(DISTINCT product) with the total product count (the CTE and IN filter are redundant).

WITH count_product AS
(
	SELECT COUNT(DISTINCT product_key) AS total
	FROM Product
)
SELECT customer_id
FROM Customer
WHERE product_key IN
			(
				SELECT product_key
				FROM Product
			)
GROUP BY customer_id
HAVING COUNT(DISTINCT product_key) = (SELECT total FROM count_product);

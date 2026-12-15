-- Title: Product Sales Analysis I
-- Source: LeetCode 1068
-- Link: https://leetcode.com/problems/product-sales-analysis-i/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: warm-up
-- Note: Simple INNER JOIN between two tables to pull in the product name.

SELECT p.product_name,
    s.year,
    s.price
FROM Sales AS s
INNER JOIN Product AS p
ON s.product_id = p.product_id;

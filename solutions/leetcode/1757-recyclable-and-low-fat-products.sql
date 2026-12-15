-- Title: Recyclable and Low Fat Products
-- Source: LeetCode 1757
-- Link: https://leetcode.com/problems/recyclable-and-low-fat-products/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: warm-up
-- Note: Simple WHERE with two AND conditions.

SELECT product_id
FROM Products
WHERE low_fats = 'Y' AND recyclable = 'Y';

-- Title: Immediate Food Delivery I
-- Source: LeetCode 1173
-- Link: https://leetcode.com/problems/immediate-food-delivery-i/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: case
-- Note: Average a CASE flag (1 or 0) multiplied by 100 to get a percentage.

SELECT ROUND(AVG(CASE WHEN order_date = customer_pref_delivery_date THEN 1 ELSE 0 END) * 100,2) AS immediate_percentage
FROM Delivery AS d;

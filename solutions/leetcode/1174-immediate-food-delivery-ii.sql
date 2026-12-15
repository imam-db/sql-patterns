-- Title: Immediate Food Delivery II
-- Source: LeetCode 1174
-- Link: https://leetcode.com/problems/immediate-food-delivery-ii/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: case, cte
-- Note: Find each customer first order date in a CTE, join back, and average a CASE flag for immediate delivery as a percentage.

WITH first_delivery AS
(
    SELECT customer_id,
        MIN(order_date) AS order_date
    FROM Delivery
    GROUP BY customer_id
)
SELECT ROUND(AVG(CASE WHEN d.order_date = d.customer_pref_delivery_date THEN 1 ELSE 0 END) * 100,2) AS immediate_percentage
FROM first_delivery AS fd
INNER JOIN Delivery AS d
ON fd.customer_id = d.customer_id
AND fd.order_date = d.order_date;

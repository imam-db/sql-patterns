-- Title: Average Selling Price
-- Source: LeetCode 1251
-- Link: https://leetcode.com/problems/average-selling-price/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: Join on product and date range, then compute a weighted average as SUM(price * units) divided by SUM(units).

SELECT p.product_id,
     ROUND(SUM(p.price * us.units)/SUM(us.units),2) AS average_price
FROM Prices AS p
INNER JOIN UnitsSold AS us
    ON p.product_id = us.product_id
WHERE us.purchase_date BETWEEN p.start_date AND p.end_date
GROUP BY p.product_id;

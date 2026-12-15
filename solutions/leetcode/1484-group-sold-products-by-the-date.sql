-- Title: Group Sold Products By The Date
-- Source: LeetCode 1484
-- Link: https://leetcode.com/problems/group-sold-products-by-the-date/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation, strings-sets
-- Note: GROUP BY date with COUNT DISTINCT and GROUP_CONCAT DISTINCT with ORDER BY to build a sorted product list.

SELECT sell_date,
    COUNT(DISTINCT product) AS num_sold,
    GROUP_CONCAT(DISTINCT product
                ORDER BY product
                SEPARATOR ",") AS products
FROM Activities
GROUP BY sell_date;

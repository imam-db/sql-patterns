-- Title: Rearrange Products Table
-- Source: LeetCode 1795
-- Link: https://leetcode.com/problems/rearrange-products-table/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: strings-sets
-- Note: Unpivot store columns into rows with UNION ALL, one SELECT per column, dropping NULL prices.

SELECT product_id,
    'store1' AS store,
    store1 AS price
FROM Products
WHERE store1 IS NOT NULL
UNION ALL
SELECT product_id,
    'store2' AS store,
    store2
FROM Products
WHERE store2 IS NOT NULL
UNION ALL
SELECT product_id,
    'store3' AS store,
    store3
FROM Products
WHERE store3 IS NOT NULL;

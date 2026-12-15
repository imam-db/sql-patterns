-- Title: Cities With Completed Trades
-- Source: DataLemur
-- Link: https://datalemur.com/questions/completed-trades
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: aggregation
-- Note: Join trades to users, filter to completed orders, and GROUP BY city with COUNT, sorted descending.

SELECT u.city, COUNT(t.order_id) AS total_orders
FROM trades AS t
INNER JOIN users AS u
  ON t.user_id = u.user_id
WHERE t.status = 'Completed'
GROUP BY u.city
ORDER BY total_orders DESC;

-- Title: Compressed Mean
-- Source: DataLemur
-- Link: https://datalemur.com/questions/alibaba-compressed-mean
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: warm-up
-- Note: Weighted average: multiply each value by its frequency, sum, divide by the total frequency, cast to decimal and round.

SELECT ROUND(SUM(item_count*order_occurrences)::DECIMAL /
  SUM(order_occurrences),1) AS mean
FROM items_per_order;

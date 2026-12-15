-- Title: 3-Topping Pizzas
-- Source: DataLemur
-- Link: https://datalemur.com/questions/pizzas-topping-cost
-- Difficulty: Hard
-- Dialect: PostgreSQL
-- Patterns: self-join
-- Note: Cross join the toppings table three times with strict alphabetical ordering to list each combination once, summing costs.

SELECT
  CONCAT(p1.topping_name, ',', p2.topping_name, ',', p3.topping_name) AS pizza,
  p1.ingredient_cost + p2.ingredient_cost + p3.ingredient_cost AS total_cost
FROM pizza_toppings AS p1
CROSS JOIN
  pizza_toppings AS p2,
  pizza_toppings AS p3
WHERE p1.topping_name < p2.topping_name
  AND p2.topping_name < p3.topping_name
ORDER BY total_cost DESC, pizza;

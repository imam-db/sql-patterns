-- Title: Maximize Prime Item Inventory
-- Source: DataLemur
-- Link: https://datalemur.com/questions/prime-warehouse-storage
-- Difficulty: Hard
-- Dialect: PostgreSQL
-- Patterns: aggregation, cte
-- Note: Total footage and item counts per type, fill the warehouse with prime bundles first, then spend leftover space on the other type (capacity is hardcoded).

WITH item_type_squarefootage AS
(
  SELECT item_type,
    SUM(square_footage) AS sum_square_footage,
    COUNT(item_id) AS total_item
  FROM inventory
  GROUP BY item_type
), all_type AS
(
  SELECT item_type,
    sum_square_footage,
    500000 AS sfw,
    FLOOR(500000 / sum_square_footage) AS items,
    500000 - ((FLOOR(500000 / sum_square_footage)) * sum_square_footage) AS remain,
    FLOOR(500000 / sum_square_footage) * total_item AS item_count,
    total_item
  FROM item_type_squarefootage
  -- WHERE item_type = 'prime_eligible'
), not_prime AS
(
SELECT
  FLOOR(remain / (SELECT sum_square_footage
                  FROM all_type
                  WHERE item_type = 'not_prime')) *
                  (SELECT total_item
                  FROM all_type
                  WHERE item_type = 'not_prime') AS item_count
FROM all_type
WHERE item_type = 'prime_eligible'
), final AS
(
  SELECT item_type,
    all_type.item_count
  FROM all_type
  WHERE item_type = 'prime_eligible'
  UNION
  SELECT 'not_prime' AS item_type,
    not_prime.item_count
  FROM not_prime
)
SELECT *
FROM final
ORDER BY item_count DESC;

# Subqueries and CTEs: one step at a time

[← All patterns](../../README.md)

## When to reach for it

- "customers whose total is **above the average** of all customers" (compare a group with an overall number)
- "the **second** highest / the maximum of the maximums" (one query depends on another's result)
- "first work out X per user, **then** use it to..." (any two-stage calculation)
- "rows whose value is the **maximum / minimum** in their group"
- "customers who bought **all** of the products" (compare a count with the total count)
- A problem you can't solve in one `SELECT` without repeating the same long expression

If you catch yourself saying "first... then...", write each "first" as its own named step.

## The idea

Most hard SQL problems are two or three easy queries stacked. A **subquery** puts one query inside another. A
**CTE** (`WITH name AS (...)`) gives a step a name so you can read the query top to bottom. They do the same job; CTEs
are just easier to read and to debug, because you can run each step alone.

The warung's orders again:

| order_id | customer | menu        | amount |
| -------- | -------- | ----------- | ------ |
| 1        | Ani      | Nasi goreng | 20000  |
| 2        | Budi     | Es teh      | 5000   |
| 3        | Ani      | Es teh      | 5000   |
| 4        | Citra    | Mie ayam    | 15000  |
| 5        | Ani      | Mie ayam    | 15000  |
| 6        | Budi     | Nasi goreng | 20000  |

Question: which customers spent more than the average customer?

Step 1 is the total per customer. Step 2 compares each total with the average of those totals.

```sql
WITH totals AS (
    SELECT customer,
           SUM(amount) AS total_spent
    FROM orders
    GROUP BY customer
)
SELECT customer,
       total_spent
FROM totals
WHERE total_spent > (SELECT AVG(total_spent) FROM totals);
```

The step `totals` gives:

| customer | total_spent |
| -------- | ----------- |
| Ani      | 40000       |
| Budi     | 25000       |
| Citra    | 15000       |

The average of the three totals is about 26667, so the final result is:

| customer | total_spent |
| -------- | ----------- |
| Ani      | 40000       |

You can't write `WHERE SUM(amount) > AVG(SUM(amount))` in one level, so the problem needs two stages. The part in
parentheses is a **scalar subquery**: it returns exactly one value and can be used like a number.

The same query works with a subquery in `FROM`, but the CTE reads better once there are more than two steps.

## Template

```sql
WITH step_one AS (
    SELECT group_col,
           SUM(value_col) AS total
    FROM some_table
    GROUP BY group_col
),
step_two AS (
    SELECT s.group_col,
           s.total,
           o.other_col
    FROM step_one AS s
    LEFT JOIN other_table AS o
           ON o.group_col = s.group_col
)
SELECT group_col, total
FROM step_two
WHERE total > (SELECT AVG(total) FROM step_one);   -- scalar subquery
```

To adapt it: write the final answer's columns first, then ask "what do I need to have computed before this?" and
make each of those a CTE. Check each CTE alone with `SELECT * FROM step_one` before you add the next.

## Pitfalls

- **A scalar subquery must return one row and one column.** More than one row is an error. No rows gives NULL, which can be useful (see the example below) or a surprise.
- **`NOT IN` with a subquery and NULL.** If the subquery returns a NULL, the `NOT IN` matches nothing. Prefer `NOT EXISTS` ([anti-joins](../03-anti-joins/README.md)).
- **Aliases.** MySQL (LeetCode) requires an alias on a subquery in `FROM`; so did PostgreSQL before version 16, so always add one.
  CTEs need MySQL 8.0 or newer, which LeetCode has.
- **Correlated subqueries run once per row.** `WHERE x > (SELECT AVG(x) FROM t AS t2 WHERE t2.g = t.g)` is clear but slow on big tables. A CTE with `GROUP BY` plus a join does the work once.
- **A CTE lives for one statement only.** You can use it several times inside the same query, but it is gone afterwards. Also don't nest five levels deep; three clean CTEs are easier to read than one tangled query.
  On PostgreSQL older than 12, a CTE was always computed in full as a barrier, which could make some queries slower than the same subquery.

## Worked examples

### [Biggest Single Number](https://leetcode.com/problems/biggest-single-number/) (LeetCode 619, Easy)

A table holds numbers that may repeat. Return the largest number that occurs only once, or NULL when there is none.

1. Inside the subquery, group by the number and keep the groups with `HAVING COUNT(num) = 1`. These are the numbers that appear once.
2. Sort them from large to small and take `LIMIT 1`. That gives the biggest one.
3. Wrap it all in an outer `SELECT (...)`. When the inner query finds no rows, a scalar subquery returns NULL, which is exactly the "no answer" result the task wants. Without the wrapper, the output would be an empty table instead.

```sql
SELECT
(
  SELECT num
  FROM MyNumbers
  GROUP BY num
  HAVING COUNT(num) = 1
  ORDER BY num DESC
  LIMIT 1
) num;
```

Solution file: [0619-biggest-single-number.sql](../../solutions/leetcode/0619-biggest-single-number.sql)

### [Market Analysis I](https://leetcode.com/problems/market-analysis-i/) (LeetCode 1158, Medium)

For every user, report their join date and how many orders they placed as a buyer during 2019. Users with no orders
must show 0.

1. Step one, in a CTE: count orders per buyer, only for orders dated in 2019. The date filter belongs in the CTE's `WHERE`.
2. Step two: start from `Users`, so that every user is in the result, and `LEFT JOIN` the CTE.
3. Users with no 2019 orders have no CTE row, so the count is NULL. `COALESCE(o.total_order, 0)` turns that into 0.

Doing the counting first and joining second also avoids the trap of putting the date filter in the `WHERE` after a left join, which would remove the users with no orders.

```sql
WITH order_2019 AS
(
    SELECT buyer_id,
        COUNT(order_id) AS total_order
    FROM Orders
    WHERE order_date BETWEEN '2019-01-01' AND '2019-12-31'
    GROUP BY buyer_id
)

SELECT u.user_id AS buyer_id,
    u.join_date,
    COALESCE(o.total_order,0) AS orders_in_2019
FROM Users AS u
LEFT JOIN order_2019 AS o
ON u.user_id = o.buyer_id;
```

Solution file: [1158-market-analysis-i.sql](../../solutions/leetcode/1158-market-analysis-i.sql)

### [Supercloud Customer](https://datalemur.com/questions/supercloud-customer) (DataLemur, Medium)

Find the customers who hold contracts in every product category the company offers.

1. Step one, in a CTE: join contracts to products and count the **distinct** categories each customer has.
2. Step two: count the distinct categories in the whole products table, with a scalar subquery.
3. Keep the customers whose own count equals the overall count. If a customer has all categories, the two numbers match.

```sql
WITH customer_category AS
(
  SELECT cc.customer_id,
    COUNT(DISTINCT p.product_category) AS total_category
  FROM customer_contracts AS cc
  INNER JOIN products AS p
    ON cc.product_id = p.product_id
  GROUP BY cc.customer_id
)
SELECT customer_id
FROM customer_category
WHERE total_category = (SELECT COUNT(DISTINCT product_category) FROM products);
```

This "has all of them" idea (a count compared with a total) appears in many problems. `DISTINCT` is what stops a
customer with several contracts in one category from being counted twice.

Solution file: [supercloud-customer.sql](../../solutions/datalemur/supercloud-customer.sql)

## Practice

<!-- practice:start -->
25 problems in this collection use this pattern.

| Problem | Source | Difficulty | Solution | Note |
| --- | --- | --- | --- | --- |
| [Histogram of Tweets](https://datalemur.com/questions/sql-histogram-tweets) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/sql-histogram-tweets.sql) | Count tweets per user in 2022 in a CTE, then group users by that count to build the histogram. |
| [IBM db2 Product Analytics](https://datalemur.com/questions/sql-ibm-db2-product-analytics) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/sql-ibm-db2-product-analytics.sql) | LEFT JOIN employees to their quarter's queries to keep zero-query employees, count unique queries each, then count employees per total. |
| [Laptop vs. Mobile Viewership](https://datalemur.com/questions/laptop-mobile-viewership) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/laptop-mobile-viewership.sql) | Two CTEs count laptop views and non-laptop views separately, then combine them into one row. |
| [Pharmacy Analytics (Part 2)](https://datalemur.com/questions/non-profitable-drugs) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/non-profitable-drugs.sql) | Compute profit per drug with HAVING below zero, then aggregate by manufacturer to count drugs and total loss. |
| [Average Time of Process per Machine](https://leetcode.com/problems/average-time-of-process-per-machine/) | LeetCode 1661 | Easy | [MySQL](../../solutions/leetcode/1661-average-time-of-process-per-machine.sql) | Split start and end events into two CTEs, join on machine and process, and average the time difference per machine. |
| [Students and Examinations](https://leetcode.com/problems/students-and-examinations/) | LeetCode 1280 | Easy | [MySQL](../../solutions/leetcode/1280-students-and-examinations.sql) | CROSS JOIN students and subjects in a CTE, LEFT JOIN exams, and COUNT matches per pair (the CTE join has no ON clause). |
| [Fill Missing Client Data](https://datalemur.com/questions/fill-missing-product) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/fill-missing-product.sql) | A running COUNT of non-null values forms group ids, then FIRST_VALUE per group fills each gap forward. |
| [Histogram of Users and Purchases](https://datalemur.com/questions/histogram-users-purchases) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/histogram-users-purchases.sql) | A window MAX finds each user's latest date; keep rows on that date and COUNT DISTINCT products per user. |
| [Department Highest Salary](https://leetcode.com/problems/department-highest-salary/) | LeetCode 184 | Medium | [MySQL](../../solutions/leetcode/0184-department-highest-salary.sql) | Rank salaries within each department using RANK so ties all keep rank 1, then filter to rank 1 in the outer query. |
| [Game Play Analysis IV](https://leetcode.com/problems/game-play-analysis-iv/) | LeetCode 550 | Medium | [MySQL](../../solutions/leetcode/0550-game-play-analysis-iv.sql) | Find each first login date in a CTE, LEFT JOIN activity on first date plus one day, and divide matched players by all players. |
| [Immediate Food Delivery II](https://leetcode.com/problems/immediate-food-delivery-ii/) | LeetCode 1174 | Medium | [MySQL](../../solutions/leetcode/1174-immediate-food-delivery-ii.sql) | Find each customer first order date in a CTE, join back, and average a CASE flag for immediate delivery as a percentage. |
| [Investments in 2016](https://leetcode.com/problems/investments-in-2016/) | LeetCode 585 | Medium | [MySQL](../../solutions/leetcode/0585-investments-in-2016.sql) | Use COUNT OVER partitions in a CTE to flag shared values and unique locations, then SUM the matching rows. |
| [Last Person to Fit in the Bus](https://leetcode.com/problems/last-person-to-fit-in-the-bus/) | LeetCode 1204 | Medium | [MySQL](../../solutions/leetcode/1204-last-person-to-fit-in-the-bus.sql) | Compute a running total of weight with SUM OVER ordered by turn, then take the last row within the limit using ORDER BY DESC LIMIT 1. |
| [Market Analysis I](https://leetcode.com/problems/market-analysis-i/) | LeetCode 1158 | Medium | [MySQL](../../solutions/leetcode/1158-market-analysis-i.sql) | Count 2019 orders per buyer in a CTE, then LEFT JOIN from users and COALESCE missing counts to 0. |
| [Movie Rating](https://leetcode.com/problems/movie-rating/) | LeetCode 1341 | Medium | [MySQL](../../solutions/leetcode/1341-movie-rating.sql) | Two CTEs pick the top user by count and top movie by average rating with LIMIT 1, combined using UNION ALL (a date filter is commented out in the first CTE). |
| [Nth Highest Salary](https://leetcode.com/problems/nth-highest-salary/) | LeetCode 177 | Medium | [MySQL](../../solutions/leetcode/0177-nth-highest-salary.sql) | Take distinct salaries in a CTE, number them descending with ROW_NUMBER, and return the one whose number equals N. |
| [Product Price at a Given Date](https://leetcode.com/problems/product-price-at-a-given-date/) | LeetCode 1164 | Medium | [MySQL](../../solutions/leetcode/1164-product-price-at-a-given-date.sql) | Use ROW_NUMBER per product to pick the latest change on or before the date, then LEFT JOIN and COALESCE to a default price. |
| [Product Sales Analysis III](https://leetcode.com/problems/product-sales-analysis-iii/) | LeetCode 1070 | Medium | [MySQL](../../solutions/leetcode/1070-product-sales-analysis-iii.sql) | Compute each product first year with MIN in a CTE, then join back to Sales to fetch that year rows. |
| [Restaurant Growth](https://leetcode.com/problems/restaurant-growth/) | LeetCode 1321 | Medium | [MySQL](../../solutions/leetcode/1321-restaurant-growth.sql) | Total amounts per day in a CTE, then use a RANGE window of 6 preceding days for the moving sum and average, skipping the first 6 days. |
| [Second Highest Salary](https://leetcode.com/problems/second-highest-salary/) | LeetCode 176 | Medium | [MySQL](../../solutions/leetcode/0176-second-highest-salary.sql) | Dedupe salaries with GROUP BY, number them descending with ROW_NUMBER, then pick rank 2 in a scalar subquery so a missing row gives NULL. |
| [Department vs. Company Salary](https://datalemur.com/questions/sql-department-company-salary-comparison) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/sql-department-company-salary-comparison.sql) | CTEs compute the company and department average pay for one month; CASE labels each department higher, lower or same. |
| [Maximize Prime Item Inventory](https://datalemur.com/questions/prime-warehouse-storage) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/prime-warehouse-storage.sql) | Total footage and item counts per type, fill the 500,000 sq ft warehouse (given by the task) with prime bundles first, then spend the leftover space on non-prime bundles. |
| [Median Google Search Frequency](https://datalemur.com/questions/median-search-freq) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/median-search-freq.sql) | Expand each value into one row per user with generate_series, then take PERCENTILE_CONT(0.5) for the median. |
| [Department Top Three Salaries](https://leetcode.com/problems/department-top-three-salaries/) | LeetCode 185 | Hard | [MySQL](../../solutions/leetcode/0185-department-top-three-salaries.sql) | Number distinct salaries per department with ROW_NUMBER in a derived table, keep numbers 1-3, and join back to get employee names. |
| [Human Traffic of Stadium](https://leetcode.com/problems/human-traffic-of-stadium/) | LeetCode 601 | Hard | [MySQL](../../solutions/leetcode/0601-human-traffic-of-stadium.sql) | Gaps-and-islands: subtract ROW_NUMBER from id so consecutive ids share a group key, then keep groups with at least 3 rows. |
<!-- practice:end -->

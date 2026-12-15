# Self-joins: comparing rows of one table

[← All patterns](../../README.md)

## When to reach for it

- "employees who earn more than their **manager**" (the manager is a row in the same table)
- "compare each row with the **previous day**" when the dates are in one table
- "**pairs** of items / users / products that..."
- "count the **direct reports** of each manager"
- "find rows where a column matches another row's column in the same table"
- "friends of friends", or any parent-child relationship stored in one table (`manager_id` pointing to `id`)

The clue is that two rows of the *same table* take part in one condition.

## The idea

A self-join is a normal join where both sides are the same table. You give the table two different aliases and pretend
there are two copies: one plays the "child" role, the other the "parent" role.

Take a small `staff` table:

| id | name  | salary | manager_id |
| -- | ----- | ------ | ---------- |
| 1  | Ani   | 10000  | NULL       |
| 2  | Budi  | 8000   | 1          |
| 3  | Citra | 12000  | 1          |
| 4  | Dedi  | 9000   | 3          |

Question: who earns more than their manager?

```sql
SELECT e.name
FROM staff AS e
INNER JOIN staff AS m
        ON e.manager_id = m.id
WHERE e.salary > m.salary;
```

Think of the join as building one wide row per employee, with the manager's columns next to it:

| e.name | e.salary | m.name | m.salary |
| ------ | -------- | ------ | -------- |
| Budi   | 8000     | Ani    | 10000    |
| Citra  | 12000    | Ani    | 10000    |
| Dedi   | 9000     | Citra  | 12000    |

`WHERE e.salary > m.salary` keeps only the second row:

| name  |
| ----- |
| Citra |

Ani has no manager (`manager_id` is NULL), so she never joins to anything and is dropped by the `INNER JOIN`. That is
what we want here.

Self-joins are also used for **pairs**. To list each pair of staff once, join on `a.id < b.id`. That removes
self-pairs (Ani with Ani) and the mirror image (Ani-Budi and Budi-Ani).

## Template

```sql
-- Parent / child (manager, referrer, category tree)
SELECT child.*, parent.some_col
FROM some_table AS child
INNER JOIN some_table AS parent
        ON child.parent_id = parent.id
WHERE child.value > parent.value;

-- Pairs from the same table
SELECT a.id, b.id
FROM some_table AS a
INNER JOIN some_table AS b
        ON a.group_id = b.group_id
       AND a.id < b.id;

-- Count children per parent
SELECT parent.id, COUNT(DISTINCT child.id) AS n_children
FROM some_table AS child
INNER JOIN some_table AS parent
        ON child.parent_id = parent.id
GROUP BY parent.id
HAVING COUNT(DISTINCT child.id) >= 5;
```

To adapt it: first say in words which alias is which role. Then write the `ON` that links them, and put the comparison in
`ON` or `WHERE`.

## Pitfalls

- **You must alias both copies.** Without aliases, SQL can't tell which `salary` you mean.
- **Inner vs left join.** An `INNER JOIN` drops rows that have no partner, such as the top boss with a NULL manager. If those rows must stay, use a `LEFT JOIN` and handle the NULLs.
- **Pairs are counted twice.** Joining `a.id <> b.id` gives both (Ani, Budi) and (Budi, Ani). Use `a.id < b.id` for unordered pairs.
- **Dates with gaps.** Joining on `id + 1` assumes there are no missing rows. For "previous day", join on the date itself: `DATEDIFF(a.d, b.d) = 1` in MySQL (LeetCode), or `a.d = b.d + 1` / `a.d - b.d = 1` in PostgreSQL (DataLemur).
- **Alternatives and cost.** A self-join on a big table can multiply rows. For "compare with the previous or next row", `LAG` and `LEAD` ([chapter 7](../07-lag-lead/README.md)) are usually cleaner and faster.
  Note that PostgreSQL only accepts `SELECT e2.name ... GROUP BY e2.id` when `id` is the primary key; MySQL has a similar rule.

## Worked examples

### [Employees Earning More Than Their Managers](https://leetcode.com/problems/employees-earning-more-than-their-managers/) (LeetCode 181, Easy)

Each employee row has a pointer to the manager's id. List the employees whose salary is higher than their manager's.

1. The manager is another row in the same table, so join `Employee` to itself. `e1` is the employee and `e2` is the manager.
2. The link is `e1.ManagerId = e2.Id`.
3. After the join, both salaries are on the same row, so a plain `WHERE e1.Salary > e2.Salary` finishes the job.

```sql
SELECT e1.Name AS Employee
FROM Employee AS e1
INNER JOIN Employee AS e2
ON e1.ManagerId = e2.Id
WHERE e1.Salary > e2.Salary;
```

Solution file: [0181-employees-earning-more-than-their-managers.sql](../../solutions/leetcode/0181-employees-earning-more-than-their-managers.sql)

### [Managers with at Least 5 Direct Reports](https://leetcode.com/problems/managers-with-at-least-5-direct-reports/) (LeetCode 570, Medium)

Find the managers who have at least five people reporting directly to them.

1. Join the table to itself the same way: `e1` is the report, `e2` is the manager, linked by `e1.managerId = e2.id`.
2. Now each row is one report with the manager's columns attached. Group by the manager, `e2.id`.
3. `COUNT(DISTINCT e1.id)` counts the people in each group.
4. "At least 5" is a condition on a group, so use `HAVING`.
5. Select the manager's name. The name is fine here because it depends on the grouped `id`.

```sql
SELECT e2.name
FROM Employee AS e1
INNER JOIN Employee AS e2
    ON e1.managerId = e2.id
GROUP BY e2.id
HAVING COUNT(DISTINCT e1.id) >= 5;
```

This mixes two patterns: the self-join builds the manager-report pairs, and the [aggregation](../01-aggregation/README.md) counts them.

Solution file: [0570-managers-with-at-least-5-direct-reports.sql](../../solutions/leetcode/0570-managers-with-at-least-5-direct-reports.sql)

### [Frequently Purchased Pairs](https://datalemur.com/questions/frequently-purchased-pairs) (DataLemur, Medium)

Using a transactions table and a products table, count how many different product pairs were bought together in the same transaction.

1. A CTE joins each transaction line to its product, so only known products are paired.
2. Self-join the CTE on `p1.transaction_id = p2.transaction_id`, so we only pair items from the same basket.
3. The extra condition `p1.product_id < p2.product_id` removes pairing an item with itself and keeps each pair in one order only.
4. `COUNT(DISTINCT (p1.product_id, p2.product_id))` counts each pair once, even when many baskets contain it.

```sql
WITH purchase_info AS (
  SELECT
    transactions.product_id,
    transactions.transaction_id
  FROM transactions
  INNER JOIN products
    ON transactions.product_id = products.product_id
)

SELECT COUNT(DISTINCT (p1.product_id, p2.product_id)) AS combo_num
FROM purchase_info AS p1
INNER JOIN purchase_info AS p2
  ON p1.transaction_id = p2.transaction_id
  AND p1.product_id < p2.product_id;
```

The `<` trick is the part to remember. The `DISTINCT` matters too: with plain `COUNT(*)`, two baskets that both hold
apel and pisang would count as two combinations instead of one. Counting a row value with `COUNT(DISTINCT (a, b))` is
PostgreSQL syntax. In MySQL, write `COUNT(DISTINCT a, b)` instead.

Solution file: [frequently-purchased-pairs.sql](../../solutions/datalemur/frequently-purchased-pairs.sql)

## Practice

<!-- practice:start -->
10 problems in this collection use this pattern.

| Problem | Source | Difficulty | Solution | Note |
| --- | --- | --- | --- | --- |
| [Well Paid Employees](https://datalemur.com/questions/sql-well-paid-employees) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/sql-well-paid-employees.sql) | Self-join employee to itself through manager_id and keep employees who earn more than their manager. |
| [Employees Earning More Than Their Managers](https://leetcode.com/problems/employees-earning-more-than-their-managers/) | LeetCode 181 | Easy | [MySQL](../../solutions/leetcode/0181-employees-earning-more-than-their-managers.sql) | Join the table to itself on the manager id and keep rows whose salary exceeds the manager row salary. |
| [Rising Temperature](https://leetcode.com/problems/rising-temperature/) | LeetCode 197 | Easy | [MySQL](../../solutions/leetcode/0197-rising-temperature.sql) | Self-join the table on a one-day DATEDIFF and compare the two temperature values. |
| [The Number of Employees Which Report to Each Employee](https://leetcode.com/problems/the-number-of-employees-which-report-to-each-employee/) | LeetCode 1731 | Easy | [MySQL](../../solutions/leetcode/1731-the-number-of-employees-which-report-to-each-employee.sql) | Self-join employees to their manager, GROUP BY manager, and use COUNT with a rounded AVG of age. |
| [FAANG Stock Min-Max (Part 1)](https://datalemur.com/questions/sql-bloomberg-stock-min-max-1) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/sql-bloomberg-stock-min-max-1.sql) | Rank prices ascending and descending per ticker, then self-join the ranked CTE to pair the top rank with the bottom rank. |
| [Frequently Purchased Pairs](https://datalemur.com/questions/frequently-purchased-pairs) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/frequently-purchased-pairs.sql) | Self-join items on the same transaction with p1.product_id < p2.product_id, then count distinct product pairs. |
| [International Call Percentage](https://datalemur.com/questions/international-call-percentage) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/international-call-percentage.sql) | Join phone_info twice (caller and receiver), flag country mismatches with CASE, and AVG the flag as a percentage. |
| [Managers with at Least 5 Direct Reports](https://leetcode.com/problems/managers-with-at-least-5-direct-reports/) | LeetCode 570 | Medium | [MySQL](../../solutions/leetcode/0570-managers-with-at-least-5-direct-reports.sql) | Self-join employees to their manager, GROUP BY the manager, and keep those with HAVING COUNT of at least 5. |
| [Tree Node](https://leetcode.com/problems/tree-node/) | LeetCode 608 | Medium | [MySQL](../../solutions/leetcode/0608-tree-node.sql) | LEFT self-join on parent id, GROUP BY node, and use CASE over COUNTs of parent and child links to label the node type. |
| [3-Topping Pizzas](https://datalemur.com/questions/pizzas-topping-cost) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/pizzas-topping-cost.sql) | Cross join the toppings table three times with strict alphabetical ordering to list each combination once, summing costs. |
<!-- practice:end -->

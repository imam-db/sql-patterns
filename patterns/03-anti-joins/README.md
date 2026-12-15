# Anti-joins: finding what's missing

[← All patterns](../../README.md)

## When to reach for it

- "customers / users / products that **never**..."
- "... **without** any orders / transactions / matching record"
- "... **who did not** do X" or "that have **no** Y"
- "rows that are in table A but **not in** table B"
- "find the missing ones" (employees with no salary, orders with no payment)
- "...less than N **or** none at all", where zero matches must still appear in the result

The giveaway is that the answer comes from the rows that have **no partner** in another table, so there is nothing to
`SELECT` from that other table.

## The idea

A normal join keeps rows that have a match. An **anti-join** keeps the rows that do **not**. SQL has no `ANTI JOIN`
keyword, so there are three common ways to write it.

Our warung has two tables:

`customers`

| id | name  |
| -- | ----- |
| 1  | Ani   |
| 2  | Budi  |
| 3  | Citra |

`orders`

| order_id | customer_id |
| -------- | ----------- |
| 10       | 1           |
| 11       | 1           |
| 12       | 3           |

Question: which customers never ordered? The answer is Budi.

**1. `NOT EXISTS`** (clear and safe):

```sql
SELECT c.name
FROM customers AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders AS o
    WHERE o.customer_id = c.id
);
```

**2. `LEFT JOIN ... IS NULL`**:

```sql
SELECT c.name
FROM customers AS c
LEFT JOIN orders AS o
       ON o.customer_id = c.id
WHERE o.order_id IS NULL;
```

The `LEFT JOIN` keeps every customer. For Budi there is no order, so every column from `o` is NULL. The `WHERE`
then keeps exactly those rows. Always test a column that can't be NULL in the real data, such as the order's primary key.

**3. `NOT IN`** (works, but read the pitfalls first):

```sql
SELECT name
FROM customers
WHERE id NOT IN (SELECT customer_id FROM orders);
```

All three return:

| name |
| ---- |
| Budi |

## Template

```sql
-- Option A: NOT EXISTS
SELECT a.*
FROM table_a AS a
WHERE NOT EXISTS (
    SELECT 1
    FROM table_b AS b
    WHERE b.a_id = a.id
      AND b.extra_condition          -- optional: "no X in 2020"
);

-- Option B: LEFT JOIN ... IS NULL
SELECT a.*
FROM table_a AS a
LEFT JOIN table_b AS b
       ON b.a_id = a.id
      AND b.extra_condition          -- filters on b go in ON
WHERE b.id IS NULL;                  -- b.id is a never-NULL column
```

To adapt it: decide which table you want rows from (A) and which table must have no match (B). If the problem says
"never did X in a period", put the period condition inside the subquery or in the `ON`, not in the outer `WHERE`.

## Pitfalls

- **`NOT IN` and NULL.** If the subquery returns even one NULL, `NOT IN` returns no rows at all, because `x NOT IN (1, NULL)` is never true. Prefer `NOT EXISTS`, or filter with `WHERE col IS NOT NULL` inside the subquery.
- **Filter on the right table in `ON`, not `WHERE`.** `LEFT JOIN o ... WHERE o.date >= '2020-01-01'` throws away the NULL rows and silently turns your join into an inner join. Put the condition in `ON`.
- **Check the right column for NULL.** `WHERE o.amount IS NULL` also matches rows that exist but have a NULL amount. Use the key.
- **"Less than N or none" is not a pure anti-join.** To keep customers with a small value or no row at all, use `LEFT JOIN` with `WHERE b.value < N OR b.value IS NULL`. Plain `WHERE b.value < N` would drop the unmatched rows, because comparing NULL gives unknown.
- **Dialects.** All three forms run on both MySQL (LeetCode) and PostgreSQL (DataLemur). If you need "in either table but not both" or "all rows from both sides", PostgreSQL has `FULL OUTER JOIN`; MySQL does not and you must `UNION` a left and a right join.

## Worked examples

### [Customers Who Never Order](https://leetcode.com/problems/customers-who-never-order/) (LeetCode 183, Easy)

From a customers table and an orders table, list the customers who have placed no orders.

1. We want rows from `Customers` that have **no** matching row in `Orders`, which is the anti-join shape.
2. Write a correlated subquery that looks for an order with the same customer id.
3. `NOT EXISTS` keeps a customer only when that subquery finds nothing. `SELECT 1` is enough, because only the existence matters, not the data.

```sql
SELECT c.name AS Customers
FROM Customers AS c
WHERE NOT EXISTS
(
    SELECT 1
    FROM Orders AS o
    WHERE o.customerId = c.id
);
```

Solution file: [0183-customers-who-never-order.sql](../../solutions/leetcode/0183-customers-who-never-order.sql)

### [Employee Bonus](https://leetcode.com/problems/employee-bonus/) (LeetCode 577, Easy)

List each employee's name and bonus, but only for employees whose bonus is under 1000 or who have no bonus record at all.

1. Employees without a bonus row must still appear, so start from `Employee` and use a `LEFT JOIN` to `Bonus`.
2. For an employee with no bonus, `b.bonus` is NULL after the join.
3. The comparison `b.bonus < 1000` is unknown for NULL, so add `OR b.bonus IS NULL` to keep those people. Without it, the unmatched employees disappear.

```sql
SELECT e.name,
       b.bonus
FROM Employee AS e
LEFT JOIN Bonus AS b
    ON e.empId = b.empId
WHERE b.bonus < 1000 OR b.bonus IS NULL;
```

Solution file: [0577-employee-bonus.sql](../../solutions/leetcode/0577-employee-bonus.sql)

### [Advertiser Status](https://datalemur.com/questions/updated-status) (DataLemur, Hard)

Advertisers have a status from last year, and a separate table lists who paid today. Work out each user's new status
(new, existing, churned or resurrected). Some users appear in only one of the two tables.

1. The hard part is that a user can be in only one table: an advertiser who didn't pay today, or a payer who has no advertiser record yet. We need the rows with no partner on **both** sides.
2. PostgreSQL has `FULL OUTER JOIN` for this. The solution builds the same thing by hand with two `LEFT JOIN`s, one from each side, combined with `UNION`.
3. Now each user has a `status` (NULL if brand new) and a `paid` value (NULL if they didn't pay).
4. A `CASE` turns the combination into the answer: no payment means `CHURN`, a payment from a non-churned user means `EXISTING`, a payment from a churned user means `RESURRECT`, and no old status means `NEW`.

```sql
WITH payment_status AS (
SELECT
  advertiser.user_id,
  advertiser.status,
  payment.paid
FROM advertiser
LEFT JOIN daily_pay AS payment
  ON advertiser.user_id = payment.user_id

UNION

SELECT
  payment.user_id,
  advertiser.status,
  payment.paid
FROM daily_pay AS payment
LEFT JOIN advertiser
  ON advertiser.user_id = payment.user_id
)

SELECT
  user_id,
  CASE WHEN paid IS NULL THEN 'CHURN'
  	WHEN status != 'CHURN' AND paid IS NOT NULL THEN 'EXISTING'
  	WHEN status = 'CHURN' AND paid IS NOT NULL THEN 'RESURRECT'
  	WHEN status IS NULL THEN 'NEW'
  END AS new_status
FROM payment_status
ORDER BY user_id;
```

On PostgreSQL the whole `UNION` block can be replaced by a single `FULL OUTER JOIN`, but the two-sided version shows
how you would do it in MySQL.

Solution file: [updated-status.sql](../../solutions/datalemur/updated-status.sql)

## Practice

<!-- practice:start -->
9 problems in this collection use this pattern.

| Problem | Source | Difficulty | Solution | Note |
| --- | --- | --- | --- | --- |
| [Page With No Likes](https://datalemur.com/questions/sql-page-with-no-likes) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/sql-page-with-no-likes.sql) | LEFT JOIN likes onto pages, GROUP BY page, and keep pages whose like count is zero. |
| [Customer Who Visited but Did Not Make Any Transactions](https://leetcode.com/problems/customer-who-visited-but-did-not-make-any-transactions/) | LeetCode 1581 | Easy | [MySQL](../../solutions/leetcode/1581-customer-who-visited-but-did-not-make-any-transactions.sql) | LEFT JOIN visits to transactions, flag visits without a match with CASE in a CTE, then SUM flags per customer (trailing commented-out lines remain). |
| [Customers Who Never Order](https://leetcode.com/problems/customers-who-never-order/) | LeetCode 183 | Easy | [MySQL](../../solutions/leetcode/0183-customers-who-never-order.sql) | NOT EXISTS keeps customers that have no matching row in the orders table. |
| [Delete Duplicate Emails](https://leetcode.com/problems/delete-duplicate-emails/) | LeetCode 196 | Easy | [MySQL](../../solutions/leetcode/0196-delete-duplicate-emails.sql) | Find the smallest id per email with GROUP BY and MIN, then delete every row whose id is NOT IN that set. |
| [Employee Bonus](https://leetcode.com/problems/employee-bonus/) | LeetCode 577 | Easy | [MySQL](../../solutions/leetcode/0577-employee-bonus.sql) | LEFT JOIN the bonus table and keep rows with a small bonus or no matching bonus row (NULL check). |
| [Employees Whose Manager Left the Company](https://leetcode.com/problems/employees-whose-manager-left-the-company/) | LeetCode 1978 | Easy | [MySQL](../../solutions/leetcode/1978-employees-whose-manager-left-the-company.sql) | NOT IN on the manager id keeps employees whose manager no longer exists in the table, filtered by a salary condition. |
| [Employees With Missing Information](https://leetcode.com/problems/employees-with-missing-information/) | LeetCode 1965 | Easy | [MySQL](../../solutions/leetcode/1965-employees-with-missing-information.sql) | Use NOT IN in both directions to find ids missing from either table, combined with UNION and sorted. |
| [Sales Analysis III](https://leetcode.com/problems/sales-analysis-iii/) | LeetCode 1084 | Easy | [MySQL](../../solutions/leetcode/1084-sales-analysis-iii.sql) | Join products, keep sales within the date range, and exclude products with any sale outside it using NOT IN. |
| [Sales Person](https://leetcode.com/problems/sales-person/) | LeetCode 607 | Easy | [MySQL](../../solutions/leetcode/0607-sales-person.sql) | NOT IN excludes salespeople that appear in a subquery of orders joined to the target company. |
<!-- practice:end -->

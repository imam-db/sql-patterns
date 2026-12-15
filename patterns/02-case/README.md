# CASE: conditional logic and pivoting

[← All patterns](../../README.md)

## When to reach for it

- "count / sum only the ones that..." (approved, cancelled, weekend, over a threshold)
- "show each X as its own column" (one column per month, per category, per payment method)
- "what percentage / rate of... did Y", where the numerator is a subset of the group
- "label each row as high / medium / low", or any bucketing by ranges
- "swap", "flip", "replace A with B" inside one column
- "in one query, give me both the total and the total for Z"

If you are tempted to run the same query twice with a different `WHERE` and glue the results together, use a `CASE`.

## The idea

`CASE WHEN condition THEN value ... ELSE value END` is SQL's if / else. It runs once per row and returns one value,
so you can use it anywhere an expression fits: in `SELECT`, `ORDER BY`, inside an aggregate.

The most useful form is **conditional aggregation**: put a `CASE` inside `SUM`, `COUNT` or `AVG`. Each row
contributes to the total only when its condition is true. With one `CASE` per output column you get a **pivot**:
rows turn into columns.

A tiny table of a warung's payments:

| payment_id | customer | method | amount |
| ---------- | -------- | ------ | ------ |
| 1          | Ani      | cash   | 20000  |
| 2          | Ani      | qris   | 15000  |
| 3          | Budi     | cash   | 5000   |
| 4          | Citra    | qris   | 12000  |
| 5          | Citra    | qris   | 8000   |
| 6          | Budi     | cash   | 10000  |

Question: for each customer, how much was paid in cash and how much by QRIS?

```sql
SELECT customer,
       SUM(CASE WHEN method = 'cash' THEN amount ELSE 0 END) AS cash_total,
       SUM(CASE WHEN method = 'qris' THEN amount ELSE 0 END) AS qris_total
FROM payments
GROUP BY customer;
```

| customer | cash_total | qris_total |
| -------- | ---------- | ---------- |
| Ani      | 20000      | 15000      |
| Budi     | 15000      | 0          |
| Citra    | 0          | 20000      |

The `GROUP BY` makes one row per customer. Inside each group, the first `CASE` turns every non-cash payment into 0, so
the `SUM` only adds the cash ones. The second `CASE` does the same for QRIS.

For rates, `AVG(CASE WHEN cond THEN 1 ELSE 0 END)` is the share of rows that meet the condition. It is a neat way to
write "percentage of...", because the average of 1s and 0s is the fraction of 1s.

## Template

```sql
SELECT group_col,
       COUNT(*) AS total_rows,
       SUM(CASE WHEN condition_a THEN 1 ELSE 0 END)        AS n_a,
       SUM(CASE WHEN condition_b THEN value_col ELSE 0 END) AS sum_b,
       AVG(CASE WHEN condition_a THEN 1.0 ELSE 0 END)      AS share_a,
       CASE WHEN SUM(value_col) >= 100 THEN 'high' ELSE 'low' END AS label
FROM some_table
GROUP BY group_col;
```

To adapt it: write one `CASE` per column you want in the output, and keep `ELSE 0` (or no `ELSE`, see below) on purpose.
For labels without aggregation, drop the `GROUP BY` and use `CASE` directly on the row's columns.

## Pitfalls

- **`ELSE` decides between 0 and NULL.** Without an `ELSE`, a non-matching row gives NULL. `SUM` ignores NULLs, so
  it still works, but a group with no match gets NULL instead of 0. With `AVG`, the difference is big: `AVG(CASE WHEN c THEN 1 END)` ignores the non-matching rows and returns 1 instead of a fraction.
- **`COUNT(CASE ... END)` counts non-NULL values.** `COUNT(CASE WHEN c THEN 1 END)` works because the missing `ELSE` gives NULL. But `COUNT(CASE WHEN c THEN 1 ELSE 0 END)` counts every row, because 0 is not NULL.
- **Order matters.** `CASE` returns on the first `WHEN` that is true. Put narrow conditions before broad ones, for example `>= 100` before `>= 50`.
- **Integer division.** In PostgreSQL (DataLemur), `SUM(...) / COUNT(*)` on integers drops the decimals. Cast first: `SUM(...)::numeric / COUNT(*)`, or use `1.0` in the `CASE`. MySQL (LeetCode) returns a decimal for `/`.
- **Dialect shortcuts.** MySQL treats a comparison as 1 or 0, so `SUM(state = 'approved')` works there. PostgreSQL does not allow that on its booleans, but has `COUNT(*) FILTER (WHERE state = 'approved')`, which is the same idea in a cleaner form.
  Date formatting differs too: `DATE_FORMAT(d, '%Y-%m')` in MySQL, `TO_CHAR(d, 'YYYY-MM')` in PostgreSQL.

## Worked examples

### [Reformat Department Table](https://leetcode.com/problems/reformat-department-table/) (LeetCode 1179, Easy)

A table stores one row per department per month with the revenue. Produce one row per department and one column per
month (January to December).

1. One output row per department means `GROUP BY id`.
2. For each month column, use `SUM(CASE WHEN month = 'Jan' THEN revenue END)`. Only the January row survives the `CASE`, and `SUM` of that single value is just the value.
3. Months with no row for that department end up as NULL. That is what we want here, because "no data" is not the same as "zero revenue".
4. Repeat for all twelve months. It is verbose, but it is exactly the pivot pattern.

```sql
SELECT id,
    SUM(CASE WHEN month = 'Jan' THEN revenue END) AS Jan_Revenue,
    SUM(CASE WHEN month = 'Feb' THEN revenue END) AS Feb_Revenue,
    SUM(CASE WHEN month = 'Mar' THEN revenue END) AS Mar_Revenue,
    SUM(CASE WHEN month = 'Apr' THEN revenue END) AS Apr_Revenue,
    SUM(CASE WHEN month = 'May' THEN revenue END) AS May_Revenue,
    SUM(CASE WHEN month = 'Jun' THEN revenue END) AS Jun_Revenue,
    SUM(CASE WHEN month = 'Jul' THEN revenue END) AS Jul_Revenue,
    SUM(CASE WHEN month = 'Aug' THEN revenue END) AS Aug_Revenue,
    SUM(CASE WHEN month = 'Sep' THEN revenue END) AS Sep_Revenue,
    SUM(CASE WHEN month = 'Oct' THEN revenue END) AS Oct_Revenue,
    SUM(CASE WHEN month = 'Nov' THEN revenue END) AS Nov_Revenue,
    SUM(CASE WHEN month = 'Dec' THEN revenue END) AS Dec_Revenue
FROM Department
GROUP BY id;
```

Solution file: [1179-reformat-department-table.sql](../../solutions/leetcode/1179-reformat-department-table.sql)

### [Monthly Transactions I](https://leetcode.com/problems/monthly-transactions-i/) (LeetCode 1193, Medium)

For every month and country, report how many transactions there were, how many were approved, and the total amount
overall and for approved ones only.

1. Turn the date into a month label with `DATE_FORMAT(trans_date, '%Y-%m')` (MySQL), and group by that label and `country`.
2. `COUNT(*)` gives all transactions, and `SUM(amount)` gives the total amount. Both are plain aggregates.
3. For the approved counts, use `SUM(CASE WHEN state = 'approved' THEN 1 ELSE 0 END)`. The `1` makes it a counter.
4. For the approved amount, the same `CASE` returns `amount` instead of `1`.

```sql
SELECT DATE_FORMAT(trans_date,'%Y-%m') AS month,
    country,
    COUNT(*) AS trans_count,
    SUM(CASE WHEN state = 'approved' THEN 1 ELSE 0 END) AS approved_count,
    SUM(amount) AS trans_total_amount,
    SUM(CASE WHEN state = 'approved' THEN amount ELSE 0 END) AS approved_total_amount
FROM Transactions
GROUP BY DATE_FORMAT(trans_date,'%Y-%m'),
    country;
```

Solution file: [1193-monthly-transactions-i.sql](../../solutions/leetcode/1193-monthly-transactions-i.sql)

### [Sending vs. Opening Snaps](https://datalemur.com/questions/time-spent-snaps) (DataLemur, Medium)

For every age group, work out what share of the time spent on the app went to sending snaps and what share went to opening them.

1. Join the activity table to the age-group table so each activity row knows its age bucket.
2. In a CTE, group by age bucket and pivot with two `SUM(CASE ...)`, one for `'send'` and one for `'open'`.
3. In the final `SELECT`, divide each by `send + open` and multiply by 100. Doing the pivot first keeps the percentage formula easy to read.

```sql
WITH agebucket_time AS
(
  SELECT ab.age_bucket,
    SUM(CASE WHEN a.activity_type = 'send' THEN time_spent ELSE 0 END) AS time_spent,
    SUM(CASE WHEN a.activity_type = 'open' THEN time_spent ELSE 0 END) AS time_open
  FROM activities AS a
  INNER JOIN age_breakdown AS ab
    ON a.user_id = ab.user_id
  GROUP BY ab.age_bucket
)
SELECT age_bucket,
  ROUND(time_spent / (time_spent+time_open) * 100,2) AS send_perc,
  ROUND(time_open / (time_spent+time_open) * 100,2) AS open_perc
FROM agebucket_time;
```

The activity types in this table include more than `send` and `open`, and the `CASE` simply ignores the others,
which is the point of conditional aggregation.

Solution file: [time-spent-snaps.sql](../../solutions/datalemur/time-spent-snaps.sql)

## Practice

<!-- practice:start -->
23 problems in this collection use this pattern.

| Problem | Source | Difficulty | Solution | Note |
| --- | --- | --- | --- | --- |
| [App Click-through Rate (CTR)](https://datalemur.com/questions/click-through-rate) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/click-through-rate.sql) | Conditional aggregation: count clicks and impressions with SUM(CASE ...), divide as decimals per app, filtered to one year. |
| [Who Made Quota?](https://datalemur.com/questions/oracle-sales-quota) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/oracle-sales-quota.sql) | Sum deals per employee in a CTE, join to quotas, and label each employee with CASE. |
| [Calculate Special Bonus](https://leetcode.com/problems/calculate-special-bonus/) | LeetCode 1873 | Easy | [MySQL](../../solutions/leetcode/1873-calculate-special-bonus.sql) | CASE returns the salary when the id is odd and the name does not start with M, else 0. |
| [Immediate Food Delivery I](https://leetcode.com/problems/immediate-food-delivery-i/) | LeetCode 1173 | Easy | [MySQL](../../solutions/leetcode/1173-immediate-food-delivery-i.sql) | Average a CASE flag (1 or 0) multiplied by 100 to get a percentage. |
| [Queries Quality and Percentage](https://leetcode.com/problems/queries-quality-and-percentage/) | LeetCode 1211 | Easy | [MySQL](../../solutions/leetcode/1211-queries-quality-and-percentage.sql) | GROUP BY query name, average rating over position, and average a CASE flag for poor ratings as a percentage. |
| [Reformat Department Table](https://leetcode.com/problems/reformat-department-table/) | LeetCode 1179 | Easy | [MySQL](../../solutions/leetcode/1179-reformat-department-table.sql) | Pivot months into columns with SUM(CASE WHEN month = ...) and GROUP BY id. |
| [Swap Salary](https://leetcode.com/problems/swap-salary/) | LeetCode 627 | Easy | [MySQL](../../solutions/leetcode/0627-swap-salary.sql) | UPDATE with a CASE expression flips one value to the other in a single statement. |
| [Triangle Judgement](https://leetcode.com/problems/triangle-judgement/) | LeetCode 610 | Easy | [MySQL](../../solutions/leetcode/0610-triangle-judgement.sql) | CASE applies the three triangle-inequality checks and labels each row Yes or No. |
| [International Call Percentage](https://datalemur.com/questions/international-call-percentage) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/international-call-percentage.sql) | Join phone_info twice (caller and receiver), flag country mismatches with CASE, and AVG the flag as a percentage. |
| [Odd and Even Measurements](https://datalemur.com/questions/odd-even-measurements) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/odd-even-measurements.sql) | Number readings per day with ROW_NUMBER, then SUM(CASE) on odd or even position to pivot into two columns. |
| [Patient Support Analysis (Part 2)](https://datalemur.com/questions/uncategorized-calls-percentage) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/uncategorized-calls-percentage.sql) | SUM(CASE) counts calls with blank, n/a or NULL category; divide by all calls as a percentage. |
| [Sending vs. Opening Snaps](https://datalemur.com/questions/time-spent-snaps) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/time-spent-snaps.sql) | Conditional SUM(CASE) of send and open time per age bucket, then each share as a percentage of the total. |
| [Signup Activation Rate](https://datalemur.com/questions/signup-confirmation-rate) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/signup-confirmation-rate.sql) | SUM(CASE) counts confirmed signups; divide by total rows after casting to decimal. |
| [Swapped Food Delivery](https://datalemur.com/questions/sql-swapped-food-delivery) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/sql-swapped-food-delivery.sql) | Group ids into consecutive pairs with ROUND(id/2), then CASE swaps odd and even ids in full pairs and leaves a lone last id as is. |
| [Capital Gain/Loss](https://leetcode.com/problems/capital-gainloss/) | LeetCode 1393 | Medium | [MySQL](../../solutions/leetcode/1393-capital-gainloss.sql) | GROUP BY stock and SUM a CASE that negates buy prices so the total is net gain or loss. |
| [Confirmation Rate](https://leetcode.com/problems/confirmation-rate/) | LeetCode 1934 | Medium | [MySQL](../../solutions/leetcode/1934-confirmation-rate.sql) | LEFT JOIN signups to confirmations, GROUP BY user, and average a CASE flag so users with no rows get 0. |
| [Exchange Seats](https://leetcode.com/problems/exchange-seats/) | LeetCode 626 | Medium | [MySQL](../../solutions/leetcode/0626-exchange-seats.sql) | CASE swaps neighbouring ids using MOD and LEAD to detect the last odd row (bug risk: LEAD OVER() has no ORDER BY, so row order is not guaranteed). |
| [Immediate Food Delivery II](https://leetcode.com/problems/immediate-food-delivery-ii/) | LeetCode 1174 | Medium | [MySQL](../../solutions/leetcode/1174-immediate-food-delivery-ii.sql) | Find each customer first order date in a CTE, join back, and average a CASE flag for immediate delivery as a percentage. |
| [Monthly Transactions I](https://leetcode.com/problems/monthly-transactions-i/) | LeetCode 1193 | Medium | [MySQL](../../solutions/leetcode/1193-monthly-transactions-i.sql) | GROUP BY month (DATE_FORMAT) and country, with plain counts and sums plus conditional SUM(CASE) for approved rows. |
| [Tree Node](https://leetcode.com/problems/tree-node/) | LeetCode 608 | Medium | [MySQL](../../solutions/leetcode/0608-tree-node.sql) | LEFT self-join on parent id, GROUP BY node, and use CASE over COUNTs of parent and child links to label the node type. |
| [Advertiser Status](https://datalemur.com/questions/updated-status) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/updated-status.sql) | UNION of two LEFT JOINs emulates a full outer join, then CASE assigns churn, existing, resurrect or new status. |
| [Department vs. Company Salary](https://datalemur.com/questions/sql-department-company-salary-comparison) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/sql-department-company-salary-comparison.sql) | CTEs compute the company and department average pay for one month; CASE labels each department higher, lower or same. |
| [Trips and Users](https://leetcode.com/problems/trips-and-users/) | LeetCode 262 | Hard | [MySQL](../../solutions/leetcode/0262-trips-and-users.sql) | Filter to unbanned users, group by day, and average a CASE flag for cancelled status to get the rate (the CTE reuses the table name users). |
<!-- practice:end -->

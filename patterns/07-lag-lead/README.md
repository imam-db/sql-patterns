# LAG and LEAD: compare with the previous row

[← All patterns](../../README.md)

## When to reach for it

Look for these phrases in the problem:

- "compared with the **previous** day (month, row, order)"
- "the **next** event after this one" or "time until the following call"
- "**consecutive**" days, ids or rows, such as "numbers that appear at least three times in a row"
- "growth", "change" or "difference" between a period and the one before it (month over month, year over year)
- "two payments within 10 minutes of each other" or "a gap of more than N days"

The common thread is that **one row needs to see its neighbour**. Before window functions this meant a self-join; `LAG` and `LEAD` do it in one pass.

## The idea

`LAG(col)` returns the value of `col` from the previous row, and `LEAD(col)` returns it from the next row. "Previous" and "next" are defined by the `ORDER BY` inside `OVER`. If you add `PARTITION BY`, each group is looked at on its own, so the first row of every group has no previous row.

Both take an optional offset (`LAG(col, 2)` looks two rows back) and an optional default for rows that have no neighbour (`LAG(col, 1, 0)`).

A warung's daily sales, `daily_sales`:

| sale_date | sales |
| --- | --- |
| 2024-03-01 | 120000 |
| 2024-03-02 | 150000 |
| 2024-03-03 | 90000 |
| 2024-03-04 | 90000 |

```sql
SELECT sale_date,
       sales,
       LAG(sales) OVER (ORDER BY sale_date)         AS prev_sales,
       sales - LAG(sales) OVER (ORDER BY sale_date) AS change
FROM daily_sales;
```

| sale_date | sales | prev_sales | change |
| --- | --- | --- | --- |
| 2024-03-01 | 120000 | NULL | NULL |
| 2024-03-02 | 150000 | 120000 | 30000 |
| 2024-03-03 | 90000 | 150000 | -60000 |
| 2024-03-04 | 90000 | 90000 | 0 |

The first day has no previous day, so `prev_sales` is `NULL` and so is `change`.

**Consecutive problems** use the same tool. To find values that repeat three times in a row, compare each row with the next two:

```sql
WHERE col = LEAD(col, 1) OVER (ORDER BY id)
  AND col = LEAD(col, 2) OVER (ORDER BY id)
```

Window functions cannot go in `WHERE` directly, so compute the neighbours in a CTE first and filter afterwards (see the template).

## Template

```sql
WITH with_neighbours AS (
    SELECT id_col,
           value_col,
           order_col,
           LAG(value_col)  OVER (PARTITION BY group_col ORDER BY order_col) AS prev_value,
           LEAD(value_col) OVER (PARTITION BY group_col ORDER BY order_col) AS next_value
    FROM some_table
)
SELECT *
FROM with_neighbours
WHERE value_col = prev_value            -- or: value_col - prev_value > 0, next_value IS NULL, ...
;
```

Use `LAG` to look back and `LEAD` to look forward. Use `PARTITION BY` when each user or product has its own sequence. For growth, compute `(curr - prev) / prev` in the outer query.

## Pitfalls

- **Always write the `ORDER BY`.** Without it "previous" means nothing, and the database may return rows in any order. `LAG(x) OVER (PARTITION BY user_id)` can run, but the answer is not reliable.
- **The first row gets `NULL`.** Any comparison with `NULL` is false, so the first row of each partition silently drops out of a `WHERE` filter, and a growth calculation returns `NULL` there. Pass a default (`LAG(x, 1, 0)`) or handle it with `COALESCE`, but only when a zero is truly the right value.
- **Gaps are not "consecutive".** `LAG` looks at the previous *row*, not the previous *day*. If a date is missing, the previous row is two days back. For "consecutive days" compare dates explicitly: PostgreSQL `date - prev_date = 1`, MySQL `DATEDIFF(date, prev_date) = 1`. For "consecutive ids", check that the ids differ by one as well as the values being equal.
- **Duplicate order values.** If two rows tie on the `ORDER BY` column, which one counts as "previous" is arbitrary. Aggregate to one row per day first, or add a tie-breaker.
- **Dialect notes.** Syntax is identical in both, but MySQL needs version 8.0 or later. Time differences differ: PostgreSQL subtracts timestamps to get an interval (`EXTRACT(EPOCH FROM b - a)` gives seconds), while MySQL uses `TIMESTAMPDIFF(SECOND, a, b)`.

## Worked examples

### [Consecutive Numbers](https://leetcode.com/problems/consecutive-numbers/)

LeetCode 180, Medium. In a log table of numbered rows, find every number that shows up in at least three rows in a row.

1. Order the rows by `id` and pull in the next row's value with `LEAD(num)` and the one after with `LEAD(num, 2)`.
2. If the current value equals both, then three rows in a row share it. A `CASE` returns the number in that case and `NULL` otherwise.
3. Filtering on a window result needs a CTE, so the `CASE` lives in `src` and the outer query keeps the non-`NULL` rows.
4. `DISTINCT` removes repeats when a run is longer than three.

```sql
WITH src as
(
SELECT CASE WHEN t.num = LEAD(t.num) OVER(ORDER BY id)
    AND t.num = LEAD(t.num,2) OVER(ORDER BY id)
    THEN t.num
    ELSE NULL END as ConsecutiveNums
FROM Logs t
)
SELECT DISTINCT src.ConsecutiveNums
FROM src
WHERE src.ConsecutiveNums IS NOT NULL;
```

Solution file: [0180-consecutive-numbers.sql](../../solutions/leetcode/0180-consecutive-numbers.sql)

### [Patient Support Analysis (Part 3)](https://datalemur.com/questions/patient-call-history)

DataLemur, Hard. Count the patients who called support again within a week of a previous call.

1. For each policy holder, order their calls by time and use `LEAD` to attach the time of the **next** call to every call.
2. The last call of a person has no next call, so `next_call` is `NULL`. The comparison later is false for it, which is what we want.
3. Subtract the two timestamps in PostgreSQL to get an interval, and use `EXTRACT(epoch FROM ...)` to turn it into seconds.
4. Keep rows where the gap is at most 7 days, written as `7*3600*24` seconds.
5. A patient might have several such pairs, so count distinct patients.

```sql
WITH cte AS
(
SELECT policy_holder_id,
  call_received,
  LEAD(call_received) OVER (PARTITION BY policy_holder_id ORDER BY call_received ASC) AS next_call
FROM callers
)

SELECT COUNT(DISTINCT policy_holder_id) AS patient_count
FROM cte
WHERE EXTRACT(epoch FROM next_call-call_received) <= 7*3600*24;
```

Solution file: [patient-call-history.sql](../../solutions/datalemur/patient-call-history.sql)

## Practice

<!-- practice:start -->
9 problems in this collection use this pattern.

| Problem | Source | Difficulty | Solution | Note |
| --- | --- | --- | --- | --- |
| [Fill Missing Client Data](https://datalemur.com/questions/fill-missing-product) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/fill-missing-product.sql) | A running COUNT of non-null values forms group ids, then FIRST_VALUE per group fills each gap forward. |
| [Consecutive Numbers](https://leetcode.com/problems/consecutive-numbers/) | LeetCode 180 | Medium | [MySQL](../../solutions/leetcode/0180-consecutive-numbers.sql) | Compare each value with the next two rows using LEAD, keep values equal to both, then DISTINCT them (the CASE and CTE are unneeded). |
| [Exchange Seats](https://leetcode.com/problems/exchange-seats/) | LeetCode 626 | Medium | [MySQL](../../solutions/leetcode/0626-exchange-seats.sql) | CASE swaps neighbouring ids using MOD and LEAD to detect the last odd row (bug risk: LEAD OVER() has no ORDER BY, so row order is not guaranteed). |
| [Active User Retention](https://datalemur.com/questions/user-retention) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/user-retention.sql) | Distinct user-months, LAG for the previous active month, keep consecutive months, and count users for July (bug: LAG has no ORDER BY; month hardcoded). |
| [Patient Support Analysis (Part 3)](https://datalemur.com/questions/patient-call-history) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/patient-call-history.sql) | LEAD gives each caller's next call time; keep calls within seven days and count distinct policy holders. |
| [Patient Support Analysis (Part 4)](https://datalemur.com/questions/long-calls-growth) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/long-calls-growth.sql) | Count long calls per year and month, then use LAG for last month's count and compute growth (bug: LAG has no ORDER BY, so row order is not guaranteed). |
| [Repeated Payments](https://datalemur.com/questions/repeated-payments) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/repeated-payments.sql) | LAG finds the previous matching payment, EXTRACT(EPOCH) gives the gap in seconds, and a CASE flag counts gaps within 10 minutes (bug: LAG has no ORDER BY, so ordering is not guaranteed). |
| [Server Utilization Time](https://datalemur.com/questions/total-utilization-time) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/total-utilization-time.sql) | LEAD pairs each start with the next event time; sum the intervals for start rows and extract whole days with JUSTIFY_HOURS. |
| [Y-on-Y Growth Rate](https://datalemur.com/questions/yoy-growth-rate) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/yoy-growth-rate.sql) | Sum spend per product and year, LAG for the previous year's spend, then compute percent change (bug: LAG has no ORDER BY, so ordering is not guaranteed). |
<!-- practice:end -->

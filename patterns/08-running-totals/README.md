# Running totals and moving averages

[← All patterns](../../README.md)

## When to reach for it

Look for these phrases in the problem:

- "**running total**", "cumulative sum" or "year to date"
- "**moving average**", "rolling average" or "7-day average"
- "the last N days (rows) including today"
- "the last person who still fits" or "the first row where the total passes a limit"
- "each row's share of the total so far"

The common thread is that **every row needs an aggregate of the rows around it**, while still keeping its own line in the output. That is the difference from `GROUP BY`, which would collapse the rows.

## The idea

Put an aggregate function in front of `OVER (...)`. With an `ORDER BY` inside, `SUM(x) OVER (ORDER BY d)` becomes a running total: for each row it adds up `x` from the first row to this one.

You control which rows are added with a **frame**. `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW` means "this row and the two rows before it", which is a 3-row window and the basis of a moving average.

A warung's daily sales in thousands of rupiah, `daily_sales`:

| sale_date | sales |
| --- | --- |
| 2024-03-01 | 100 |
| 2024-03-02 | 120 |
| 2024-03-03 | 80 |
| 2024-03-04 | 150 |
| 2024-03-05 | 90 |

```sql
SELECT sale_date,
       sales,
       SUM(sales) OVER (ORDER BY sale_date) AS running_total,
       ROUND(AVG(sales) OVER (
           ORDER BY sale_date
           ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 2) AS moving_avg_3
FROM daily_sales;
```

| sale_date | sales | running_total | moving_avg_3 |
| --- | --- | --- | --- |
| 2024-03-01 | 100 | 100 | 100.00 |
| 2024-03-02 | 120 | 220 | 110.00 |
| 2024-03-03 | 80 | 300 | 100.00 |
| 2024-03-04 | 150 | 450 | 116.67 |
| 2024-03-05 | 90 | 540 | 106.67 |

The running total just keeps adding. The moving average only looks at the last three rows: on 4 March it is (120 + 80 + 150) / 3 = 116.67. On the first two days there are fewer than three rows available, so the average uses what exists (a "partial window"). Many problems say to drop those first rows, and you can do that by filtering in an outer query.

Add `PARTITION BY` to restart the total for each group, for example one running total per outlet.

## Template

```sql
WITH daily AS (
    SELECT date_col, SUM(amount) AS amount
    FROM some_table
    GROUP BY date_col
)
SELECT date_col,
       SUM(amount) OVER (ORDER BY date_col) AS running_total,
       AVG(amount) OVER (
           ORDER BY date_col
           ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) AS moving_avg_7
FROM daily;
```

First collapse to one row per day (the CTE), then apply the window, so that a "7-row" frame really means 7 days. For a different window length change the `6`. Add `PARTITION BY group_col` for per-group totals.

## Pitfalls

- **The default frame is not what you think.** With an `ORDER BY` and no frame, the window is `RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`. `RANGE` treats rows with the **same** `ORDER BY` value as peers and adds them all at once. If two rows share a date, both show the same running total, which includes both. Use `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` when you want a strict row-by-row total, and add a unique tie-breaker (such as an id) to the `ORDER BY`.
- **`ROWS` counts rows, not days.** `ROWS BETWEEN 6 PRECEDING` covers 7 rows, which is 7 days only if every day has exactly one row. If dates can be missing, aggregate first and fill the gaps, or use a `RANGE` frame with an interval.
- **Date-based `RANGE` frames differ by dialect.** MySQL 8 accepts `RANGE BETWEEN INTERVAL 6 DAY PRECEDING AND CURRENT ROW`. PostgreSQL (11 and later) writes the same idea as `RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW`.
- **Partial windows at the start.** The first rows average fewer values than the frame size. If the question wants "only full windows", filter out the first N-1 rows after the calculation, which needs a CTE or subquery because you cannot use a window function in `WHERE`.
- **No `ORDER BY` means a whole-group total.** `SUM(x) OVER (PARTITION BY g)` gives the same total on every row of the group. That is useful for "percent of group total", but it is not a running total.

## Worked examples

### [Last Person to Fit in the Bus](https://leetcode.com/problems/last-person-to-fit-in-the-bus/)

LeetCode 1204, Medium. People queue for a bus in a fixed order, each with a weight, and the bus has a weight limit. Find the last person who can board without going over.

1. Order the queue by `turn` and keep a running total of the weights with `SUM(weight) OVER (ORDER BY turn)`.
2. Each person's running total is the bus load after they board.
3. Filter in an outer query to the rows where the load is within 1000 (the limit in the problem).
4. Among those, the largest load belongs to the last person who fits, so sort descending and take one row.

```sql
WITH cte AS
(
    SELECT person_name,
        SUM(weight) OVER(ORDER BY turn) AS accumulative
    FROM Queue
)
SELECT person_name
FROM cte
WHERE accumulative <= 1000
ORDER BY accumulative DESC
LIMIT 1;
```

Solution file: [1204-last-person-to-fit-in-the-bus.sql](../../solutions/leetcode/1204-last-person-to-fit-in-the-bus.sql)

### [Tweets' Rolling Averages](https://datalemur.com/questions/rolling-average-tweets)

DataLemur, Medium. For every user and date, compute the average number of tweets over the latest three days, counting the current one.

1. Count tweets per user per day first. This gives one row per user and day, so the frame can count rows.
2. Partition by user so every person has their own sequence, and order by date.
3. Use `AVG(...) OVER (... ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)` for a 3-row window.
4. Round to two decimals, as the output asks.

Note that `ROWS` works here only because the solution treats each row as one day. If a user skipped a day, the window would reach one day further back than expected.

```sql
WITH usertweet_day AS
(
  SELECT user_id,
    tweet_date,
    COUNT(tweet_id) AS total_tweet
  FROM tweets
  GROUP BY user_id,
    tweet_date
  ORDER BY user_id,
    tweet_date
)
SELECT user_id,
  tweet_date,
  ROUND(AVG(total_tweet) OVER(PARTITION BY user_id
                          ORDER BY tweet_date
                          ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2) AS rolling_avg_3d
FROM usertweet_day;
```

Solution file: [rolling-average-tweets.sql](../../solutions/datalemur/rolling-average-tweets.sql)

### [Restaurant Growth](https://leetcode.com/problems/restaurant-growth/)

LeetCode 1321, Medium. For each day that has six days of history before it, report the total spend over those seven days and the average per day.

1. Sum the amount per day, because several customers can visit on the same date.
2. Use a date-based frame: `RANGE BETWEEN INTERVAL 6 DAY PRECEDING AND CURRENT ROW` (MySQL 8 syntax) adds up the seven calendar days ending today.
3. The average is that sum divided by 7, rounded to two decimals.
4. The first six days do not have a full week behind them. The query finds the first date, adds 6 days (`mindate`), and keeps only days on or after it.

```sql
WITH cte AS
(
    SELECT visited_on,
        SUM(amount) AS amount
    FROM Customer
    GROUP BY visited_on
),
final_cte AS
(
    SELECT visited_on,
        DATE_ADD(MIN(visited_on) OVER(ORDER BY visited_on), INTERVAL 6 DAY) AS mindate,
        SUM(amount) OVER(ORDER BY visited_on RANGE BETWEEN INTERVAL 6 DAY PRECEDING AND CURRENT ROW) AS amount,
        ROUND(SUM(amount) OVER(ORDER BY visited_on RANGE BETWEEN INTERVAL 6 DAY PRECEDING AND CURRENT ROW)/7,2) AS average_amount
    FROM cte
)
SELECT visited_on,
    amount,
    average_amount
FROM final_cte
WHERE visited_on >= mindate;
```

Solution file: [1321-restaurant-growth.sql](../../solutions/leetcode/1321-restaurant-growth.sql)

## Practice

<!-- practice:start -->
3 problems in this collection use this pattern.

| Problem | Source | Difficulty | Solution | Note |
| --- | --- | --- | --- | --- |
| [Tweets' Rolling Averages](https://datalemur.com/questions/rolling-average-tweets) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/rolling-average-tweets.sql) | Count tweets per user and day, then AVG over a three-row window (ROWS BETWEEN 2 PRECEDING AND CURRENT ROW). |
| [Last Person to Fit in the Bus](https://leetcode.com/problems/last-person-to-fit-in-the-bus/) | LeetCode 1204 | Medium | [MySQL](../../solutions/leetcode/1204-last-person-to-fit-in-the-bus.sql) | Compute a running total of weight with SUM OVER ordered by turn, then take the last row within the limit using ORDER BY DESC LIMIT 1. |
| [Restaurant Growth](https://leetcode.com/problems/restaurant-growth/) | LeetCode 1321 | Medium | [MySQL](../../solutions/leetcode/1321-restaurant-growth.sql) | Total amounts per day in a CTE, then use a RANGE window of 6 preceding days for the moving sum and average, skipping the first 6 days. |
<!-- practice:end -->

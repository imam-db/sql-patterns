# Dates and time buckets

[← All patterns](../../README.md)

## When to reach for it

Look for these phrases in the problem:

- "**per month**", "by week", "daily", "each year" (group rows into time buckets)
- "in the **last 30 days**", "between two dates" or "in 2022" (filter by a date range)
- "the day after", "within 7 days", "how many days between" (date arithmetic)
- "**month over month**" or "year over year" (bucket first, then compare with `LAG`)
- "first login", "latest order", "retention in the next month" (earliest or latest date per user)

The common thread is that a raw timestamp is too fine-grained. You first turn it into a **bucket** (day, month, year), then group or compare buckets.

## The idea

Most date problems have two steps: **truncate** the timestamp to the bucket you need, then `GROUP BY` that bucket. A second family of problems does arithmetic on dates, such as adding days or measuring a gap.

A small `orders` table from a warung's online shop:

| order_id | ordered_at | amount |
| --- | --- | --- |
| 1 | 2024-01-31 23:30 | 20000 |
| 2 | 2024-02-01 08:00 | 35000 |
| 3 | 2024-02-14 12:15 | 15000 |
| 4 | 2024-02-20 19:45 | 25000 |

To get revenue per month, turn each timestamp into a month label and group by it.

PostgreSQL:

```sql
SELECT DATE_TRUNC('month', ordered_at) AS month,
       SUM(amount) AS revenue
FROM orders
GROUP BY DATE_TRUNC('month', ordered_at)
ORDER BY month;
```

MySQL:

```sql
SELECT DATE_FORMAT(ordered_at, '%Y-%m') AS month,
       SUM(amount) AS revenue
FROM orders
GROUP BY DATE_FORMAT(ordered_at, '%Y-%m')
ORDER BY month;
```

| month | revenue |
| --- | --- |
| 2024-01 | 20000 |
| 2024-02 | 75000 |

(PostgreSQL shows the first of the month as a full timestamp, `2024-01-01 00:00:00`; the numbers are the same.)

For arithmetic, adding time is `ordered_at + INTERVAL '7 days'` in PostgreSQL and `DATE_ADD(ordered_at, INTERVAL 7 DAY)` in MySQL. The gap between two dates is `date_b - date_a` (an integer number of days) in PostgreSQL and `DATEDIFF(date_b, date_a)` in MySQL.

## Template

```sql
SELECT <bucket_of(date_col)> AS period,
       COUNT(*)       AS n_rows,
       SUM(amount)    AS total
FROM some_table
WHERE date_col >= DATE '2024-01-01'     -- half-open range:
  AND date_col <  DATE '2025-01-01'     -- start inclusive, end exclusive
GROUP BY <bucket_of(date_col)>
ORDER BY period;
```

Replace `<bucket_of(...)>` with `DATE_TRUNC('month', d)` (PostgreSQL) or `DATE_FORMAT(d, '%Y-%m')` (MySQL). Other buckets: `EXTRACT(YEAR FROM d)` works in both, and `TO_CHAR(d, 'YYYY-MM')` is the PostgreSQL twin of `DATE_FORMAT`.

## Pitfalls

- **Filter with a half-open range, not a function on the column.** `WHERE EXTRACT(YEAR FROM d) = 2022` works but stops the database from using an index on `d`, and `BETWEEN '2022-01-01' AND '2022-12-31'` misses rows on 31 December after midnight when the column is a timestamp. Use `d >= '2022-01-01' AND d < '2023-01-01'`.
- **Months are not unique across years.** `EXTRACT(MONTH FROM d)` merges January 2023 with January 2024. Group by year as well, or use a combined label such as `DATE_TRUNC('month', d)` or `DATE_FORMAT(d, '%Y-%m')`.
- **Time zones move the bucket.** The order at 23:30 on 31 January UTC is 06:30 on 1 February in Jakarta (WIB, UTC+7), so it falls in a different month. In PostgreSQL convert before truncating (`ordered_at AT TIME ZONE 'Asia/Jakarta'`). In MySQL use `CONVERT_TZ(...)` if the timezone tables are loaded. Ask which time zone the business uses.
- **Syntax differs between dialects.** MySQL has no `DATE_TRUNC`, and PostgreSQL has no `DATE_FORMAT` or `DATEDIFF`. Intervals are `INTERVAL '7 days'` in PostgreSQL and `INTERVAL 7 DAY` in MySQL. In PostgreSQL, subtracting two timestamps gives an interval, so use `EXTRACT(EPOCH FROM ...)` for seconds; subtracting two dates gives a whole number of days.
- **"Today" in a problem is often fixed.** Practice problems usually give a reference date ("as of 2019-07-27"). Use that date, not `CURRENT_DATE`, or your answer will drift. A "last 30 days" window that includes the reference day starts 29 days before it.

## Worked examples

### [Average Review Ratings](https://datalemur.com/questions/sql-avg-review-ratings)

DataLemur, Easy. For every product and every month, report the average star rating of its reviews.

1. The bucket is the month, so pull it out of the review date with `EXTRACT(MONTH FROM submit_date)`.
2. Group by that month and the product, and take `AVG(stars)`, rounded to two decimals.
3. `GROUP BY mth` uses the alias, which PostgreSQL allows.
4. Sort by month and then product, as the question asks.

This works because the data covers a single year. With several years you would group by year too.

```sql
SELECT EXTRACT(MONTH FROM submit_date) AS mth,
  product_id,
  ROUND(AVG(stars),2) AS avg_stars
FROM reviews
GROUP BY mth,
  product_id
ORDER BY mth , product_id;
```

Solution file: [sql-avg-review-ratings.sql](../../solutions/datalemur/sql-avg-review-ratings.sql)

### [Monthly Transactions I](https://leetcode.com/problems/monthly-transactions-i/)

LeetCode 1193, Medium. For each month and country, report how many transactions there were, how many were approved, and the total and approved amounts.

1. Build the month label with `DATE_FORMAT(trans_date, '%Y-%m')`, which keeps years apart.
2. Group by that label and the country.
3. `COUNT(*)` gives all transactions, and `SUM(CASE WHEN state = 'approved' THEN 1 ELSE 0 END)` counts only approved ones (conditional aggregation, covered in the CASE chapter).
4. The same `CASE` trick applied to the amount gives the approved total.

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

### [Game Play Analysis IV](https://leetcode.com/problems/game-play-analysis-iv/)

LeetCode 550, Medium. Out of all players, find the fraction who logged in again on the day right after their first login.

1. In a CTE, find each player's first login with `MIN(event_date)` and compute the following day with `DATE_ADD(..., INTERVAL 1 DAY)`.
2. `LEFT JOIN` the activity table back on the same player where the event date equals that next day. Players who did not return get no match.
3. Count distinct players that matched, and divide by the number of players in the CTE. Counting a column from the right side of a left join skips the unmatched rows.
4. Round to two decimals.

```sql
WITH cte AS
(
    SELECT a.player_id,
        MIN(event_date) AS first_login,
        DATE_ADD(MIN(event_date), INTERVAL 1 DAY) AS next_day
    FROM Activity AS a
    GROUP BY a.player_id
)
SELECT ROUND(COUNT(DISTINCT a.player_id)/ COUNT(DISTINCT cte.player_id), 2) AS fraction
FROM cte
LEFT JOIN Activity AS a
    ON cte.player_id = a.player_id
    AND cte.next_day = a.event_date;
```

Solution file: [0550-game-play-analysis-iv.sql](../../solutions/leetcode/0550-game-play-analysis-iv.sql)

## Practice

<!-- practice:start -->
13 problems in this collection use this pattern.

| Problem | Source | Difficulty | Solution | Note |
| --- | --- | --- | --- | --- |
| [Average Post Hiatus (Part 1)](https://datalemur.com/questions/sql-average-post-hiatus-1) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/sql-average-post-hiatus-1.sql) | GROUP BY user with MAX minus MIN of post dates, extract the days, and filter to users with a positive gap. |
| [Average Review Ratings](https://datalemur.com/questions/sql-avg-review-ratings) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/sql-avg-review-ratings.sql) | Extract the month from the date, GROUP BY month and product, and take the rounded AVG of stars. |
| [Rising Temperature](https://leetcode.com/problems/rising-temperature/) | LeetCode 197 | Easy | [MySQL](../../solutions/leetcode/0197-rising-temperature.sql) | Self-join the table on a one-day DATEDIFF and compare the two temperature values. |
| [User Activity for the Past 30 Days I](https://leetcode.com/problems/user-activity-for-the-past-30-days-i/) | LeetCode 1141 | Easy | [MySQL](../../solutions/leetcode/1141-user-activity-for-the-past-30-days-i.sql) | Filter to a 30-day window built with DATE_SUB, then GROUP BY day with COUNT DISTINCT users. |
| [Game Play Analysis IV](https://leetcode.com/problems/game-play-analysis-iv/) | LeetCode 550 | Medium | [MySQL](../../solutions/leetcode/0550-game-play-analysis-iv.sql) | Find each first login date in a CTE, LEFT JOIN activity on first date plus one day, and divide matched players by all players. |
| [Monthly Transactions I](https://leetcode.com/problems/monthly-transactions-i/) | LeetCode 1193 | Medium | [MySQL](../../solutions/leetcode/1193-monthly-transactions-i.sql) | GROUP BY month (DATE_FORMAT) and country, with plain counts and sums plus conditional SUM(CASE) for approved rows. |
| [Restaurant Growth](https://leetcode.com/problems/restaurant-growth/) | LeetCode 1321 | Medium | [MySQL](../../solutions/leetcode/1321-restaurant-growth.sql) | Total amounts per day in a CTE, then use a RANGE window of 6 preceding days for the moving sum and average, skipping the first 6 days. |
| [Active User Retention](https://datalemur.com/questions/user-retention) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/user-retention.sql) | Distinct user-months, LAG for the previous active month, keep consecutive months, and count users for July (bug: LAG has no ORDER BY; month hardcoded). |
| [Patient Support Analysis (Part 3)](https://datalemur.com/questions/patient-call-history) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/patient-call-history.sql) | LEAD gives each caller's next call time; keep calls within seven days and count distinct policy holders. |
| [Patient Support Analysis (Part 4)](https://datalemur.com/questions/long-calls-growth) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/long-calls-growth.sql) | Count long calls per year and month, then use LAG for last month's count and compute growth (bug: LAG has no ORDER BY, so row order is not guaranteed). |
| [Repeated Payments](https://datalemur.com/questions/repeated-payments) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/repeated-payments.sql) | LAG finds the previous matching payment, EXTRACT(EPOCH) gives the gap in seconds, and a CASE flag counts gaps within 10 minutes (bug: LAG has no ORDER BY, so ordering is not guaranteed). |
| [Server Utilization Time](https://datalemur.com/questions/total-utilization-time) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/total-utilization-time.sql) | LEAD pairs each start with the next event time; sum the intervals for start rows and extract whole days with JUSTIFY_HOURS. |
| [Y-on-Y Growth Rate](https://datalemur.com/questions/yoy-growth-rate) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/yoy-growth-rate.sql) | Sum spend per product and year, LAG for the previous year's spend, then compute percent change (bug: LAG has no ORDER BY, so ordering is not guaranteed). |
<!-- practice:end -->

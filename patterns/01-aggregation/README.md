# Aggregation and HAVING

[← All patterns](../../README.md)

## When to reach for it

Look for wording that asks about a **group** instead of a single row:

- "for each customer / department / month, the total / average / count of..."
- "customers (or users, or pairs) who did X at least N times", which is the signal for `HAVING`
- "find duplicates", meaning rows that appear more than once
- "the person with the most / the largest number of...", which is a `GROUP BY`, then `ORDER BY ... LIMIT 1`
- "what percentage of ... did Y", usually a count divided by a count
- "how many users have exactly N orders" (a histogram), which is aggregating an aggregate

If the answer has one row per *something*, and that something is not one row of the input table, you need `GROUP BY`.

## The idea

`GROUP BY` squashes many rows into one row per group. Every column in the `SELECT` must then be either a group
column or wrapped in an aggregate function (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`).

The key to the pattern is the order SQL runs things:

1. `FROM` / `JOIN` builds the rows
2. `WHERE` filters **individual rows**
3. `GROUP BY` makes the groups
4. `HAVING` filters **whole groups**, so it can use aggregates
5. `SELECT`, `ORDER BY`, `LIMIT`

That is why `WHERE COUNT(*) >= 2` is an error, and `HAVING COUNT(*) >= 2` is the fix.

Here is a tiny table of a warung's orders:

| order_id | customer | menu       | amount |
| -------- | -------- | ---------- | ------ |
| 1        | Ani      | Nasi goreng | 20000 |
| 2        | Budi     | Es teh     | 5000   |
| 3        | Ani      | Es teh     | 5000   |
| 4        | Citra    | Mie ayam   | 15000  |
| 5        | Ani      | Mie ayam   | 15000  |
| 6        | Budi     | Nasi goreng | 20000 |

Question: which customers ordered at least twice, and how much did each spend?

```sql
SELECT customer,
       COUNT(*)    AS orders,
       SUM(amount) AS total_spent
FROM orders
GROUP BY customer
HAVING COUNT(*) >= 2
ORDER BY total_spent DESC;
```

| customer | orders | total_spent |
| -------- | ------ | ----------- |
| Ani      | 3      | 40000       |
| Budi     | 2      | 25000       |

Citra has one order, so her group is removed by `HAVING`. If you only wanted orders above 10000 to be counted at all,
that condition goes in `WHERE`, because it is about single rows and it runs before the groups are built.

## Template

```sql
SELECT group_col,
       COUNT(*)        AS n_rows,
       SUM(value_col)  AS total,
       AVG(value_col)  AS average
FROM some_table
WHERE row_level_condition          -- filters rows before grouping
GROUP BY group_col
HAVING COUNT(*) >= 3               -- filters groups after grouping
ORDER BY total DESC
LIMIT 1;                           -- only for "the top one"
```

To adapt it: choose the group column(s) first, then decide what each output column means for a whole group. For
"how many have exactly N", wrap the query in a second `GROUP BY` over the first result.

## Pitfalls

- **`COUNT(*)` vs `COUNT(col)` vs `COUNT(DISTINCT col)`.** `COUNT(*)` counts rows. `COUNT(col)` skips NULLs. `COUNT(DISTINCT col)` also
  removes repeats. After a `LEFT JOIN`, `COUNT(*)` gives 1 for a group with no match, while `COUNT(right_table.id)` gives 0.
- **`WHERE` vs `HAVING`.** Filter rows with `WHERE` (it is faster, because fewer rows reach the grouping step), and filter on an aggregate with `HAVING`.
- **NULLs.** `SUM`, `AVG`, `MIN` and `MAX` ignore NULLs, so `AVG` may not be what you expect. `SUM` of nothing is NULL, not 0, so wrap with `COALESCE(..., 0)` if you need a zero.
- **Ties.** `ORDER BY total DESC LIMIT 1` returns one arbitrary row among ties. If the problem says "all the customers with the most...", compare against `MAX` instead (see [subqueries](../05-subqueries-and-ctes/README.md)) or use a ranking window.
- **Dialects.** MySQL (LeetCode) lets you use a `SELECT` alias in `HAVING` and `GROUP BY`; PostgreSQL (DataLemur) lets you do that in `GROUP BY` but not in `HAVING`.
  PostgreSQL also rejects a column that is neither grouped nor aggregated, while older MySQL settings allow it silently and return a random value. Also, in PostgreSQL `5 / 2` is `2` (integer division), so cast one side, for example `COUNT(*)::numeric / total`. MySQL gives `2.5000`.

## Worked examples

### [Actors and Directors Who Cooperated At Least Three Times](https://leetcode.com/problems/actors-and-directors-who-cooperated-at-least-three-times/) (LeetCode 1050, Easy)

Given a table that lists which actor worked with which director in each film, find every actor-director pair that
appears three or more times.

1. The thing we are counting is a **pair**, so we group by both columns: `actor_id, director_id`.
2. Each row in a group is one shared film, so `COUNT(*)` is the number of collaborations.
3. "At least three" is a condition on the count, so it goes in `HAVING`, not `WHERE`.

```sql
SELECT actor_id,
    director_id
FROM ActorDirector
GROUP BY actor_id,
    director_id
HAVING COUNT(*) >= 3;
```

Solution file: [1050-actors-and-directors-who-cooperated-at-least-three-times.sql](../../solutions/leetcode/1050-actors-and-directors-who-cooperated-at-least-three-times.sql)

### [Data Science Skills](https://datalemur.com/questions/matching-skills) (DataLemur, Easy)

From a table with one row per candidate per skill, list the candidates who have all three skills Python, Tableau
and PostgreSQL.

1. Use `WHERE` to keep only the rows for those three skills. This is a row-level filter, so it belongs before the grouping.
2. Group by candidate. Each group now holds only the rows for the target skills.
3. A candidate who has all three has exactly three rows left, so `HAVING COUNT(*) > 2` keeps them.

```sql
SELECT candidate_id
FROM candidates
WHERE skill IN ( 'Python' , 'Tableau' , 'PostgreSQL' )
GROUP BY candidate_id
HAVING COUNT(*) > 2
ORDER BY candidate_id;
```

This works because a candidate can't list the same skill twice. If duplicates were possible, `HAVING COUNT(DISTINCT skill) = 3`
would be safer. It is the same "has all of the set" idea you meet again in the `Customers Who Bought All Products` style of problem.

Solution file: [matching-skills.sql](../../solutions/datalemur/matching-skills.sql)

### [Friend Requests II: Who Has the Most Friends](https://leetcode.com/problems/friend-requests-ii-who-has-the-most-friends/) (LeetCode 602, Medium)

Each accepted friend request is stored once, as a requester and an accepter. Find the person with the largest number of friends.

1. A person can show up on either side, so one grouping is not enough. Count the rows per `requester_id`, and count the rows per `accepter_id`.
2. Stack the two results with `UNION ALL` (not `UNION`, which would merge equal rows and lose counts).
3. Group the stacked result by person and `SUM` the two counts. This is an aggregation of an aggregation.
4. `ORDER BY` the total descending and take `LIMIT 1`.

```sql
SELECT id,
    SUM(num) AS num
FROM
(
    SELECT requester_id AS id,
        COUNT(*) AS num
    FROM RequestAccepted AS ra
    GROUP BY requester_id
    UNION ALL
    SELECT accepter_id,
        COUNT(*) AS total
    FROM RequestAccepted AS ra
    GROUP BY accepter_id
) AS id_num
GROUP BY id
ORDER BY num DESC
LIMIT 1;
```

`LIMIT 1` hides ties, which is fine only when the problem promises a single winner.

Solution file: [0602-friend-requests-ii-who-has-the-most-friends.sql](../../solutions/leetcode/0602-friend-requests-ii-who-has-the-most-friends.sql)

## Practice

<!-- practice:start -->
63 problems in this collection use this pattern.

| Problem | Source | Difficulty | Solution | Note |
| --- | --- | --- | --- | --- |
| [App Click-through Rate (CTR)](https://datalemur.com/questions/click-through-rate) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/click-through-rate.sql) | Conditional aggregation: count clicks and impressions with SUM(CASE ...), divide as decimals per app, filtered to one year. |
| [Average Post Hiatus (Part 1)](https://datalemur.com/questions/sql-average-post-hiatus-1) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/sql-average-post-hiatus-1.sql) | GROUP BY user with MAX minus MIN of post dates, extract the days, and filter to users with a positive gap. |
| [Average Review Ratings](https://datalemur.com/questions/sql-avg-review-ratings) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/sql-avg-review-ratings.sql) | Extract the month from the date, GROUP BY month and product, and take the rounded AVG of stars. |
| [Cards Issued Difference](https://datalemur.com/questions/cards-issued-difference) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/cards-issued-difference.sql) | Total issuance per card and month in a CTE, then take MAX minus MIN of those totals per card. |
| [Cities With Completed Trades](https://datalemur.com/questions/completed-trades) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/completed-trades.sql) | Join trades to users, filter to completed orders, and GROUP BY city with COUNT, sorted descending. |
| [Data Science Skills](https://datalemur.com/questions/matching-skills) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/matching-skills.sql) | Filter to the three required skills, GROUP BY candidate, and keep those with all three via HAVING COUNT. |
| [Histogram of Tweets](https://datalemur.com/questions/sql-histogram-tweets) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/sql-histogram-tweets.sql) | COUNT DISTINCT users per bucket (bug: buckets by the first digit of user_id, not by each user's tweet count). |
| [IBM db2 Product Analytics](https://datalemur.com/questions/sql-ibm-db2-product-analytics) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/sql-ibm-db2-product-analytics.sql) | LEFT JOIN employees to their quarter's queries to keep zero-query employees, count unique queries each, then count employees per total. |
| [Patient Support Analysis (Part 1)](https://datalemur.com/questions/frequent-callers) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/frequent-callers.sql) | Count cases per policy holder with GROUP BY and HAVING, then count how many holders pass the threshold. |
| [Pharmacy Analytics (Part 1)](https://datalemur.com/questions/top-profitable-drugs) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/top-profitable-drugs.sql) | GROUP BY drug, compute sales minus cost, sort descending, and LIMIT 3. |
| [Pharmacy Analytics (Part 2)](https://datalemur.com/questions/non-profitable-drugs) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/non-profitable-drugs.sql) | Compute profit per drug with HAVING below zero, then aggregate by manufacturer to count drugs and total loss. |
| [Pharmacy Analytics (Part 3)](https://datalemur.com/questions/total-drugs-sales) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/total-drugs-sales.sql) | SUM sales per manufacturer, divide to millions, format with CONCAT, and sort by the rounded total. |
| [Teams Power Users](https://datalemur.com/questions/teams-power-users) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/teams-power-users.sql) | Count messages per sender within the date range, sort descending, and LIMIT to the top two. |
| [Who Made Quota?](https://datalemur.com/questions/oracle-sales-quota) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/oracle-sales-quota.sql) | Sum deals per employee in a CTE, join to quotas, and label each employee with CASE. |
| [Actors and Directors Who Cooperated At Least Three Times](https://leetcode.com/problems/actors-and-directors-who-cooperated-at-least-three-times/) | LeetCode 1050 | Easy | [MySQL](../../solutions/leetcode/1050-actors-and-directors-who-cooperated-at-least-three-times.sql) | GROUP BY the pair and keep groups with HAVING COUNT(*) at least 3. |
| [Average Selling Price](https://leetcode.com/problems/average-selling-price/) | LeetCode 1251 | Easy | [MySQL](../../solutions/leetcode/1251-average-selling-price.sql) | Join on product and date range, then compute a weighted average as SUM(price * units) divided by SUM(units). |
| [Average Time of Process per Machine](https://leetcode.com/problems/average-time-of-process-per-machine/) | LeetCode 1661 | Easy | [MySQL](../../solutions/leetcode/1661-average-time-of-process-per-machine.sql) | Split start and end events into two CTEs, join on machine and process, and average the time difference per machine. |
| [Bank Account Summary II](https://leetcode.com/problems/bank-account-summary-ii/) | LeetCode 1587 | Easy | [MySQL](../../solutions/leetcode/1587-bank-account-summary-ii.sql) | JOIN, GROUP BY account, and keep accounts with HAVING SUM above a threshold. |
| [Biggest Single Number](https://leetcode.com/problems/biggest-single-number/) | LeetCode 619 | Easy | [MySQL](../../solutions/leetcode/0619-biggest-single-number.sql) | GROUP BY the number, keep groups of size 1 with HAVING, take the max via ORDER BY DESC LIMIT 1 inside a scalar subquery so empty gives NULL. |
| [Classes More Than 5 Students](https://leetcode.com/problems/classes-more-than-5-students/) | LeetCode 596 | Easy | [MySQL](../../solutions/leetcode/0596-classes-more-than-5-students.sql) | GROUP BY class and keep groups with HAVING COUNT(DISTINCT student) at least 5. |
| [Customer Placing the Largest Number of Orders](https://leetcode.com/problems/customer-placing-the-largest-number-of-orders/) | LeetCode 586 | Easy | [MySQL](../../solutions/leetcode/0586-customer-placing-the-largest-number-of-orders.sql) | GROUP BY customer, ORDER BY the order count descending, and LIMIT 1 (ties are not handled). |
| [Customer Who Visited but Did Not Make Any Transactions](https://leetcode.com/problems/customer-who-visited-but-did-not-make-any-transactions/) | LeetCode 1581 | Easy | [MySQL](../../solutions/leetcode/1581-customer-who-visited-but-did-not-make-any-transactions.sql) | LEFT JOIN visits to transactions, flag visits without a match with CASE in a CTE, then SUM flags per customer (trailing commented-out lines remain). |
| [Daily Leads and Partners](https://leetcode.com/problems/daily-leads-and-partners/) | LeetCode 1693 | Easy | [MySQL](../../solutions/leetcode/1693-daily-leads-and-partners.sql) | GROUP BY date and make, with COUNT DISTINCT on two id columns. |
| [Delete Duplicate Emails](https://leetcode.com/problems/delete-duplicate-emails/) | LeetCode 196 | Easy | [MySQL](../../solutions/leetcode/0196-delete-duplicate-emails.sql) | Find the smallest id per email with GROUP BY and MIN, then delete every row whose id is NOT IN that set. |
| [Duplicate Emails](https://leetcode.com/problems/duplicate-emails/) | LeetCode 182 | Easy | [MySQL](../../solutions/leetcode/0182-duplicate-emails.sql) | GROUP BY the email and keep groups with HAVING COUNT greater than 1. |
| [Find Followers Count](https://leetcode.com/problems/find-followers-count/) | LeetCode 1729 | Easy | [MySQL](../../solutions/leetcode/1729-find-followers-count.sql) | GROUP BY user and COUNT followers. |
| [Find Total Time Spent by Each Employee](https://leetcode.com/problems/find-total-time-spent-by-each-employee/) | LeetCode 1741 | Easy | [MySQL](../../solutions/leetcode/1741-find-total-time-spent-by-each-employee.sql) | GROUP BY day and employee and SUM the out-minus-in time difference. |
| [Game Play Analysis I](https://leetcode.com/problems/game-play-analysis-i/) | LeetCode 511 | Easy | [MySQL](../../solutions/leetcode/0511-game-play-analysis-i.sql) | GROUP BY the player and take MIN of the date to get the first login. |
| [Group Sold Products By The Date](https://leetcode.com/problems/group-sold-products-by-the-date/) | LeetCode 1484 | Easy | [MySQL](../../solutions/leetcode/1484-group-sold-products-by-the-date.sql) | GROUP BY date with COUNT DISTINCT and GROUP_CONCAT DISTINCT with ORDER BY to build a sorted product list. |
| [List the Products Ordered in a Period](https://leetcode.com/problems/list-the-products-ordered-in-a-period/) | LeetCode 1327 | Easy | [MySQL](../../solutions/leetcode/1327-list-the-products-ordered-in-a-period.sql) | Join, filter by date range, GROUP BY product, and keep totals with HAVING SUM at least 100. |
| [Number of Unique Subjects Taught by Each Teacher](https://leetcode.com/problems/number-of-unique-subjects-taught-by-each-teacher/) | LeetCode 2356 | Easy | [MySQL](../../solutions/leetcode/2356-number-of-unique-subjects-taught-by-each-teacher.sql) | GROUP BY teacher and COUNT(DISTINCT subject). |
| [Percentage of Users Attended a Contest](https://leetcode.com/problems/percentage-of-users-attended-a-contest/) | LeetCode 1633 | Easy | [MySQL](../../solutions/leetcode/1633-percentage-of-users-attended-a-contest.sql) | GROUP BY contest, divide registrants by a scalar subquery count of all users, and sort by the percentage. |
| [Primary Department for Each Employee](https://leetcode.com/problems/primary-department-for-each-employee/) | LeetCode 1789 | Easy | [MySQL](../../solutions/leetcode/1789-primary-department-for-each-employee.sql) | UNION combines employees with only one department (GROUP BY and HAVING) and rows flagged primary. |
| [Project Employees I](https://leetcode.com/problems/project-employees-i/) | LeetCode 1075 | Easy | [MySQL](../../solutions/leetcode/1075-project-employees-i.sql) | JOIN to employees, GROUP BY project, and take a rounded AVG of years. |
| [Queries Quality and Percentage](https://leetcode.com/problems/queries-quality-and-percentage/) | LeetCode 1211 | Easy | [MySQL](../../solutions/leetcode/1211-queries-quality-and-percentage.sql) | GROUP BY query name, average rating over position, and average a CASE flag for poor ratings as a percentage. |
| [Reformat Department Table](https://leetcode.com/problems/reformat-department-table/) | LeetCode 1179 | Easy | [MySQL](../../solutions/leetcode/1179-reformat-department-table.sql) | Pivot months into columns with SUM(CASE WHEN month = ...) and GROUP BY id. |
| [Students and Examinations](https://leetcode.com/problems/students-and-examinations/) | LeetCode 1280 | Easy | [MySQL](../../solutions/leetcode/1280-students-and-examinations.sql) | CROSS JOIN students and subjects in a CTE, LEFT JOIN exams, and COUNT matches per pair (the CTE join has no ON clause). |
| [The Latest Login in 2020](https://leetcode.com/problems/the-latest-login-in-2020/) | LeetCode 1890 | Easy | [MySQL](../../solutions/leetcode/1890-the-latest-login-in-2020.sql) | Filter to the year with BETWEEN, then GROUP BY user and take MAX of the timestamp. |
| [The Number of Employees Which Report to Each Employee](https://leetcode.com/problems/the-number-of-employees-which-report-to-each-employee/) | LeetCode 1731 | Easy | [MySQL](../../solutions/leetcode/1731-the-number-of-employees-which-report-to-each-employee.sql) | Self-join employees to their manager, GROUP BY manager, and use COUNT with a rounded AVG of age. |
| [Top Travellers](https://leetcode.com/problems/top-travellers/) | LeetCode 1407 | Easy | [MySQL](../../solutions/leetcode/1407-top-travellers.sql) | LEFT JOIN users to rides, GROUP BY user, COALESCE the distance sum to 0, then sort by it descending. |
| [User Activity for the Past 30 Days I](https://leetcode.com/problems/user-activity-for-the-past-30-days-i/) | LeetCode 1141 | Easy | [MySQL](../../solutions/leetcode/1141-user-activity-for-the-past-30-days-i.sql) | Filter to a 30-day window built with DATE_SUB, then GROUP BY day with COUNT DISTINCT users. |
| [Card Launch Success](https://datalemur.com/questions/card-launch-success) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/card-launch-success.sql) | Sum issuance per card and month, RANK months per card by date, and keep each card's first month. |
| [Highest-Grossing Items](https://datalemur.com/questions/sql-highest-grossing) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/sql-highest-grossing.sql) | Sum spend per category and product, then RANK within each category and keep the top two. |
| [Histogram of Users and Purchases](https://datalemur.com/questions/histogram-users-purchases) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/histogram-users-purchases.sql) | A window MAX finds each user's latest date; keep rows on that date and COUNT DISTINCT products per user. |
| [Sending vs. Opening Snaps](https://datalemur.com/questions/time-spent-snaps) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/time-spent-snaps.sql) | Conditional SUM(CASE) of send and open time per age bucket, then each share as a percentage of the total. |
| [Supercloud Customer](https://datalemur.com/questions/supercloud-customer) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/supercloud-customer.sql) | Count distinct product categories per customer and keep customers whose count equals the total number of categories. |
| [Top 5 Artists](https://datalemur.com/questions/top-fans-rank) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/top-fans-rank.sql) | Join songs to artists, count top-10 chart songs per artist, then DENSE_RANK artists by that count and keep the top five. |
| [Tweets' Rolling Averages](https://datalemur.com/questions/rolling-average-tweets) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/rolling-average-tweets.sql) | Count tweets per user and day, then AVG over a three-row window (ROWS BETWEEN 2 PRECEDING AND CURRENT ROW). |
| [Capital Gain/Loss](https://leetcode.com/problems/capital-gainloss/) | LeetCode 1393 | Medium | [MySQL](../../solutions/leetcode/1393-capital-gainloss.sql) | GROUP BY stock and SUM a CASE that negates buy prices so the total is net gain or loss. |
| [Confirmation Rate](https://leetcode.com/problems/confirmation-rate/) | LeetCode 1934 | Medium | [MySQL](../../solutions/leetcode/1934-confirmation-rate.sql) | LEFT JOIN signups to confirmations, GROUP BY user, and average a CASE flag so users with no rows get 0. |
| [Customers Who Bought All Products](https://leetcode.com/problems/customers-who-bought-all-products/) | LeetCode 1045 | Medium | [MySQL](../../solutions/leetcode/1045-customers-who-bought-all-products.sql) | GROUP BY customer and compare COUNT(DISTINCT product) with the total product count (the CTE and IN filter are redundant). |
| [Friend Requests II: Who Has the Most Friends](https://leetcode.com/problems/friend-requests-ii-who-has-the-most-friends/) | LeetCode 602 | Medium | [MySQL](../../solutions/leetcode/0602-friend-requests-ii-who-has-the-most-friends.sql) | Count rows per requester and per accepter, UNION ALL the two counts, sum per id, and take the top one with LIMIT 1. |
| [Managers with at Least 5 Direct Reports](https://leetcode.com/problems/managers-with-at-least-5-direct-reports/) | LeetCode 570 | Medium | [MySQL](../../solutions/leetcode/0570-managers-with-at-least-5-direct-reports.sql) | Self-join employees to their manager, GROUP BY the manager, and keep those with HAVING COUNT of at least 5. |
| [Market Analysis I](https://leetcode.com/problems/market-analysis-i/) | LeetCode 1158 | Medium | [MySQL](../../solutions/leetcode/1158-market-analysis-i.sql) | Count 2019 orders per buyer in a CTE, then LEFT JOIN from users and COALESCE missing counts to 0. |
| [Monthly Transactions I](https://leetcode.com/problems/monthly-transactions-i/) | LeetCode 1193 | Medium | [MySQL](../../solutions/leetcode/1193-monthly-transactions-i.sql) | GROUP BY month (DATE_FORMAT) and country, with plain counts and sums plus conditional SUM(CASE) for approved rows. |
| [Movie Rating](https://leetcode.com/problems/movie-rating/) | LeetCode 1341 | Medium | [MySQL](../../solutions/leetcode/1341-movie-rating.sql) | Two CTEs pick the top user by count and top movie by average rating with LIMIT 1, combined using UNION ALL (a date filter is commented out in the first CTE). |
| [Product Sales Analysis III](https://leetcode.com/problems/product-sales-analysis-iii/) | LeetCode 1070 | Medium | [MySQL](../../solutions/leetcode/1070-product-sales-analysis-iii.sql) | Compute each product first year with MIN in a CTE, then join back to Sales to fetch that year rows. |
| [Tree Node](https://leetcode.com/problems/tree-node/) | LeetCode 608 | Medium | [MySQL](../../solutions/leetcode/0608-tree-node.sql) | LEFT self-join on parent id, GROUP BY node, and use CASE over COUNTs of parent and child links to label the node type. |
| [Active User Retention](https://datalemur.com/questions/user-retention) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/user-retention.sql) | Distinct user-months, LAG for the previous active month, keep consecutive months, and count users for July (bug: LAG has no ORDER BY; month hardcoded). |
| [Maximize Prime Item Inventory](https://datalemur.com/questions/prime-warehouse-storage) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/prime-warehouse-storage.sql) | Total footage and item counts per type, fill the warehouse with prime bundles first, then spend leftover space on the other type (capacity is hardcoded). |
| [Patient Support Analysis (Part 4)](https://datalemur.com/questions/long-calls-growth) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/long-calls-growth.sql) | Count long calls per year and month, then use LAG for last month's count and compute growth (bug: LAG has no ORDER BY, so row order is not guaranteed). |
| [Y-on-Y Growth Rate](https://datalemur.com/questions/yoy-growth-rate) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/yoy-growth-rate.sql) | Sum spend per product and year, LAG for the previous year's spend, then compute percent change (bug: LAG has no ORDER BY, so ordering is not guaranteed). |
| [Trips and Users](https://leetcode.com/problems/trips-and-users/) | LeetCode 262 | Hard | [MySQL](../../solutions/leetcode/0262-trips-and-users.sql) | Filter to unbanned users, group by day, and average a CASE flag for cancelled status to get the rate (the CTE reuses the table name users). |
<!-- practice:end -->

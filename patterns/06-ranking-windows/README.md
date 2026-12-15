# Ranking windows: top-N per group

[← All patterns](../../README.md)

## When to reach for it

Look for these phrases in the problem:

- "the **top 3** … **in each** …" or "the highest-paid employee in every department"
- "the **second highest** …", "the **Nth highest** …" or "the 3rd transaction of each user"
- "rank the … so that ties share the same rank" (or "with no gaps")
- "the first (or latest) row per user", where you need one whole row and not just a `MAX`
- "remove duplicates but keep one row per …"

The common thread is **order inside a group**. A plain `GROUP BY` collapses each group to one row, but here you want to keep the rows and just label them 1, 2, 3 by some ordering.

## The idea

A ranking window function numbers the rows of each group without collapsing them. You say how to split the rows (`PARTITION BY`) and how to order them inside each split (`ORDER BY`). Three functions do the numbering, and they only differ in how they treat **ties**:

- `ROW_NUMBER()` gives every row a unique number, even when values tie. Which tied row comes first is arbitrary.
- `RANK()` gives tied rows the same number and then **skips** numbers (1, 1, 3).
- `DENSE_RANK()` gives tied rows the same number and **does not skip** (1, 1, 2).

Here is a warung chain with two branches. The input, `menu_sales`:

| branch | menu | sold |
| --- | --- | --- |
| Menteng | Nasi goreng | 90 |
| Menteng | Mie ayam | 90 |
| Menteng | Soto | 80 |
| Menteng | Bakso | 70 |
| Kemang | Soto | 60 |
| Kemang | Bakso | 50 |

```sql
SELECT branch, menu, sold,
       ROW_NUMBER() OVER (PARTITION BY branch ORDER BY sold DESC) AS row_num,
       RANK()       OVER (PARTITION BY branch ORDER BY sold DESC) AS rnk,
       DENSE_RANK() OVER (PARTITION BY branch ORDER BY sold DESC) AS dense_rnk
FROM menu_sales;
```

| branch | menu | sold | row_num | rnk | dense_rnk |
| --- | --- | --- | --- | --- | --- |
| Menteng | Nasi goreng | 90 | 1 | 1 | 1 |
| Menteng | Mie ayam | 90 | 2 | 1 | 1 |
| Menteng | Soto | 80 | 3 | 3 | 2 |
| Menteng | Bakso | 70 | 4 | 4 | 3 |
| Kemang | Soto | 60 | 1 | 1 | 1 |
| Kemang | Bakso | 50 | 2 | 2 | 2 |

Look at Menteng. Nasi goreng and Mie ayam tie at 90. `ROW_NUMBER` splits them (1, 2), while the other two give both a 1. After the tie, `RANK` jumps to 3 and `DENSE_RANK` goes to 2. The partition restarts the numbering for Kemang.

To keep only the top rows, wrap the query in a CTE and filter on the rank column. The choice of function is the real decision: "top 3 **salaries**" usually means `DENSE_RANK` (three distinct values, however many people share them), while "the 3 best-paid **people**" means `ROW_NUMBER`.

## Template

```sql
WITH ranked AS (
    SELECT group_col,
           other_cols,
           DENSE_RANK() OVER (
               PARTITION BY group_col
               ORDER BY sort_col DESC
           ) AS rnk
    FROM some_table
)
SELECT group_col, other_cols
FROM ranked
WHERE rnk <= 3;
```

Swap `DENSE_RANK` for `ROW_NUMBER` when you need exactly N rows per group, or for `RANK` when gaps after ties are wanted. Drop `PARTITION BY` to rank across the whole table, and add extra `ORDER BY` columns to break ties on purpose.

## Pitfalls

- **Ties decide the function.** `ROW_NUMBER` silently drops tied rows from a "top N", and its order among ties is not guaranteed. If the question hints at ties ("everyone who earns the 2nd highest salary"), use `DENSE_RANK`. If you must pick exactly one row, add a tie-breaker column to the `ORDER BY` so the result is repeatable.
- **You cannot filter a window function in `WHERE`.** `WHERE rnk <= 3` in the same `SELECT` that computes `rnk` is an error, because `WHERE` runs before windows are calculated. Put the ranking in a CTE or subquery and filter outside, as in the template.
- **Nth highest can be empty.** If there is no second highest value, the ranking query returns zero rows, not `NULL`. Some problems expect a `NULL` result, so wrap the query as a scalar subquery (`SELECT (SELECT ...)`) or use `LIMIT 1 OFFSET 1` inside one.
- **Duplicates inflate ranks.** `ROW_NUMBER` over raw rows counts duplicate salaries as separate ranks. Either use `DENSE_RANK`, or `GROUP BY` the value first, as the Second Highest Salary example below does.
- **Dialect notes.** Window functions need MySQL 8.0 or later (older versions use variables or correlated subqueries). `rank` is a reserved word in MySQL 8, so name the column `rnk` or write it with backticks. PostgreSQL has no such trouble but lets you add `FETCH FIRST n ROWS WITH TIES` as an alternative for a single top-N.

## Worked examples

### [Rank Scores](https://leetcode.com/problems/rank-scores/)

LeetCode 178, Medium. Given a table of game scores, show each score with its position, best score first, where equal scores share a position and the next position is not skipped.

1. "Ties share a rank" and "no gaps" together point straight at `DENSE_RANK`.
2. There is no group to split by, so there is no `PARTITION BY`: the window covers the whole table.
3. Order by the score descending so the best score gets rank 1.
4. In MySQL 8, `rank` is reserved, so the output column needs backticks.

```sql
SELECT s.score,
    DENSE_RANK() OVER(ORDER BY s.score DESC) AS `rank`
FROM Scores AS s;
```

Solution file: [0178-rank-scores.sql](../../solutions/leetcode/0178-rank-scores.sql)

### [Second Highest Salary](https://leetcode.com/problems/second-highest-salary/)

LeetCode 176, Medium. Return the second largest distinct salary from an employee table, or `NULL` when there is no such salary.

1. Collapse the table to one row per salary with `GROUP BY Salary`, so equal salaries cannot take up two ranks.
2. Number those distinct salaries from the largest down with `ROW_NUMBER()`.
3. Pick the row numbered 2 in a scalar subquery.
4. A scalar subquery that finds no row yields `NULL`, which is exactly the "no second highest" answer. A bare `WHERE ranking_salary = 2` would return an empty result instead.

```sql
WITH distinct_salary AS
(
        SELECT Salary,
                ROW_NUMBER() OVER(ORDER BY Salary DESC) AS ranking_salary
        FROM Employee
        GROUP BY Salary
)
SELECT
(
SELECT Salary AS SecondHighestSalary
FROM distinct_salary
WHERE ranking_salary = 2
) AS SecondHighestSalary;
```

Solution file: [0176-second-highest-salary.sql](../../solutions/leetcode/0176-second-highest-salary.sql)

### [Top Three Salaries](https://datalemur.com/questions/sql-top-three-salaries)

DataLemur, Medium. For each department, list the employees whose salary is among the three highest salaries in that department.

1. Join employees to departments so each row carries the department name.
2. Rank within each department: `PARTITION BY` the department, `ORDER BY` salary descending.
3. Use `DENSE_RANK`, because the question is about the top three salary *values*, so people who tie must all be kept.
4. The ranking lives in a CTE, so the outer query can filter `ranking_salary <= 3`.

```sql
WITH query AS
(
    SELECT d.department_name,
    e.name,
    e.salary,
    DENSE_RANK() OVER(PARTITION BY d.department_name ORDER BY salary DESC) AS ranking_salary
    FROM employee AS e
    INNER JOIN department AS d
    ON e.department_id = d.department_id
)
SELECT department_name,
  name,
  salary
FROM query
WHERE ranking_salary <= 3;
```

Solution file: [sql-top-three-salaries.sql](../../solutions/datalemur/sql-top-three-salaries.sql)

## Practice

<!-- practice:start -->
17 problems in this collection use this pattern.

| Problem | Source | Difficulty | Solution | Note |
| --- | --- | --- | --- | --- |
| [Duplicate Job Listings](https://datalemur.com/questions/duplicate-job-listings) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/duplicate-job-listings.sql) | RANK listings within each company and title, then count the rows ranked after the first as duplicates. |
| [Card Launch Success](https://datalemur.com/questions/card-launch-success) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/card-launch-success.sql) | Sum issuance per card and month, RANK months per card by date, and keep each card's first month. |
| [Compressed Mode](https://datalemur.com/questions/alibaba-compressed-mode) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/alibaba-compressed-mode.sql) | RANK the rows by frequency in descending order in a CTE, then keep the top-ranked value (ties all returned). |
| [FAANG Stock Min-Max (Part 1)](https://datalemur.com/questions/sql-bloomberg-stock-min-max-1) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/sql-bloomberg-stock-min-max-1.sql) | Rank prices ascending and descending per ticker, then self-join the ranked CTE to pair the top rank with the bottom rank. |
| [Highest-Grossing Items](https://datalemur.com/questions/sql-highest-grossing) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/sql-highest-grossing.sql) | Sum spend per category and product, then RANK within each category and keep the top two. |
| [Odd and Even Measurements](https://datalemur.com/questions/odd-even-measurements) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/odd-even-measurements.sql) | Number readings per day with ROW_NUMBER, then SUM(CASE) on odd or even position to pivot into two columns. |
| [Second Highest Salary](https://datalemur.com/questions/sql-second-highest-salary) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/sql-second-highest-salary.sql) | RANK salaries in descending order in a CTE and select the row ranked second. |
| [Top 5 Artists](https://datalemur.com/questions/top-fans-rank) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/top-fans-rank.sql) | Join songs to artists, count top-10 chart songs per artist, then DENSE_RANK artists by that count and keep the top five. |
| [Top Three Salaries](https://datalemur.com/questions/sql-top-three-salaries) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/sql-top-three-salaries.sql) | Join employees to departments, DENSE_RANK salaries within each department, and keep ranks one to three. |
| [User's Third Transaction](https://datalemur.com/questions/sql-third-transaction) | DataLemur | Medium | [PostgreSQL](../../solutions/datalemur/sql-third-transaction.sql) | RANK each user's transactions by date, then keep the row ranked third. |
| [Department Highest Salary](https://leetcode.com/problems/department-highest-salary/) | LeetCode 184 | Medium | [MySQL](../../solutions/leetcode/0184-department-highest-salary.sql) | Rank salaries within each department using RANK so ties all keep rank 1, then filter to rank 1 in the outer query. |
| [Nth Highest Salary](https://leetcode.com/problems/nth-highest-salary/) | LeetCode 177 | Medium | [MySQL](../../solutions/leetcode/0177-nth-highest-salary.sql) | Take distinct salaries in a CTE, number them descending with ROW_NUMBER, and return the one whose number equals N. |
| [Product Price at a Given Date](https://leetcode.com/problems/product-price-at-a-given-date/) | LeetCode 1164 | Medium | [MySQL](../../solutions/leetcode/1164-product-price-at-a-given-date.sql) | Use ROW_NUMBER per product to pick the latest change on or before the date, then LEFT JOIN and COALESCE to a default price. |
| [Rank Scores](https://leetcode.com/problems/rank-scores/) | LeetCode 178 | Medium | [MySQL](../../solutions/leetcode/0178-rank-scores.sql) | DENSE_RANK ordered by score descending gives tied scores the same rank with no gaps. |
| [Second Highest Salary](https://leetcode.com/problems/second-highest-salary/) | LeetCode 176 | Medium | [MySQL](../../solutions/leetcode/0176-second-highest-salary.sql) | Dedupe salaries with GROUP BY, number them descending with ROW_NUMBER, then pick rank 2 in a scalar subquery so a missing row gives NULL. |
| [Department Top Three Salaries](https://leetcode.com/problems/department-top-three-salaries/) | LeetCode 185 | Hard | [MySQL](../../solutions/leetcode/0185-department-top-three-salaries.sql) | Number distinct salaries per department with ROW_NUMBER in a derived table, keep numbers 1-3, and join back to get employee names. |
| [Human Traffic of Stadium](https://leetcode.com/problems/human-traffic-of-stadium/) | LeetCode 601 | Hard | [MySQL](../../solutions/leetcode/0601-human-traffic-of-stadium.sql) | Gaps-and-islands: subtract ROW_NUMBER from id so consecutive ids share a group key, then keep groups with at least 3 rows. |
<!-- practice:end -->

# Strings and set operations

[← All patterns](../../README.md)

## When to reach for it

Look for these phrases in the problem:

- "names that **start with** …", "emails that **contain** …" or "match a pattern" (`LIKE`, `REGEXP`)
- "fix the capitalisation", "trim", "extract the domain" or "first N characters" (string functions)
- "list the products as a **comma-separated** string" (string aggregation)
- "**combine** the results of two queries" or "stack these tables"
- "turn columns into rows" (unpivot) or "in either table but not both"

There are two themes here. Strings are about cleaning and matching text. Set operations are about combining the **rows** of whole queries.

## The idea

**String functions** change or inspect text: `UPPER`, `LOWER`, `LENGTH`, `SUBSTRING`, `CONCAT`, `TRIM`, `REPLACE`. **Pattern matching** uses `LIKE` (where `%` means any run of characters and `_` means exactly one) or a regular expression (`REGEXP` in MySQL, `~` in PostgreSQL).

**Set operations** stack the results of two `SELECT`s that have the same number of columns with compatible types:

- `UNION ALL` keeps every row, duplicates included. It is fast.
- `UNION` removes duplicate rows from the combined result. It has to sort or hash to do so.

A tiny example. Two warung branches keep their own member list.

`members_menteng`:

| name |
| --- |
| Ani |
| Budi |

`members_kemang`:

| name |
| --- |
| Budi |
| Citra |

```sql
SELECT name FROM members_menteng
UNION
SELECT name FROM members_kemang;
```

returns three rows: Ani, Budi, Citra. Budi is listed once.

```sql
SELECT name FROM members_menteng
UNION ALL
SELECT name FROM members_kemang;
```

returns four rows: Ani, Budi, Budi, Citra. Budi appears twice, once from each table.

A rule of thumb: use `UNION` when you want a distinct list, and `UNION ALL` otherwise. Reaching for `UNION` by habit can hide bugs and slow things down.

Strings often feed into this. For example, `WHERE name LIKE 'A%'` finds every name that begins with A, and `CONCAT(UPPER(SUBSTR(name, 1, 1)), LOWER(SUBSTR(name, 2)))` turns `aNI` into `Ani`.

## Template

```sql
-- Match and clean text
SELECT CONCAT(UPPER(SUBSTR(col, 1, 1)), LOWER(SUBSTR(col, 2))) AS cleaned
FROM some_table
WHERE col LIKE 'prefix%'           -- starts with
   OR col LIKE '% word%';          -- a later word starts with it

-- Combine queries
SELECT key_col, 'source_a' AS origin, value_a AS value FROM table_x
UNION ALL
SELECT key_col, 'source_b' AS origin, value_b AS value FROM table_y;
```

Both branches of a set operation must return the same number of columns in the same order. Adding a literal "origin" column is a handy way to remember where each row came from, and it is also how you turn several columns into rows.

## Pitfalls

- **`UNION` removes duplicates, `UNION ALL` does not.** If rows from the two sides can legitimately repeat, `UNION` will silently shrink your counts. If you want a distinct list, `UNION` is correct, but then you are also paying for the de-duplication.
- **Column order and types, not names, line up.** The result takes its column names from the first `SELECT`. Mismatched types (a text column against a number) raise an error in PostgreSQL and get coerced in surprising ways in MySQL.
- **`LIKE` and case.** In MySQL, comparison with the default collation is case-insensitive, so `LIKE 'a%'` matches `Ani`. In PostgreSQL `LIKE` is case-sensitive; use `ILIKE` for case-insensitive matching. Also `%` and `_` are wildcards: to match a literal underscore, escape it.
- **NULL and concatenation.** `CONCAT` in MySQL returns `NULL` if any argument is `NULL`. In PostgreSQL, `CONCAT` ignores `NULL` arguments, but the `||` operator returns `NULL`. Wrap nullable columns in `COALESCE(col, '')` when it matters.
- **Dialect notes.** String aggregation is `GROUP_CONCAT(DISTINCT x ORDER BY x SEPARATOR ',')` in MySQL and `STRING_AGG(DISTINCT x, ',' ORDER BY x)` in PostgreSQL. Regex is `col REGEXP 'pattern'` in MySQL and `col ~ 'pattern'` in PostgreSQL. `INITCAP` capitalises words in PostgreSQL, and MySQL has no equivalent. PostgreSQL also supports `INTERSECT` and `EXCEPT`, which MySQL only has from 8.0.31; neither dialect needs them if you can use a join or `NOT EXISTS`.

## Worked examples

### [Patients With a Condition](https://leetcode.com/problems/patients-with-a-condition/)

LeetCode 1527, Easy. A patients table has a text column listing conditions as space-separated codes. Find the patients with a type 1 diabetes code, a code that begins with `DIAB1`.

1. The codes are stored in one string, so you need pattern matching rather than equality.
2. The code might be the first word, so `LIKE 'DIAB1%'` handles "the string starts with it".
3. Or it might come later, after a space, so `LIKE '% DIAB1%'` handles "some word starts with it".
4. The leading space in the second pattern matters: it stops a code such as `ADIAB1` from matching in the middle of a word.
5. Combine the two patterns with `OR`.

```sql
SELECT patient_id,
  patient_name,
  conditions
FROM Patients
WHERE conditions LIKE 'DIAB1%' OR
  conditions LIKE '% DIAB1%';
```

Solution file: [1527-patients-with-a-condition.sql](../../solutions/leetcode/1527-patients-with-a-condition.sql)

### [Rearrange Products Table](https://leetcode.com/problems/rearrange-products-table/)

LeetCode 1795, Easy. A table has one price column per store. Reshape it into one row per product and store.

1. Think of the table as three small tables, one per store column.
2. Write one `SELECT` per store. Each returns the product id, a literal store label (`'store1'`) and that store's price.
3. Skip stores that do not sell the product with `WHERE storeN IS NOT NULL`.
4. Stack the three results with `UNION ALL`. There is nothing to de-duplicate, since each branch carries a different store label, and `UNION ALL` avoids pointless work.

```sql
SELECT product_id,
    'store1' AS store,
    store1 AS price
FROM Products
WHERE store1 IS NOT NULL
UNION ALL
SELECT product_id,
    'store2' AS store,
    store2
FROM Products
WHERE store2 IS NOT NULL
UNION ALL
SELECT product_id,
    'store3' AS store,
    store3
FROM Products
WHERE store3 IS NOT NULL;
```

Solution file: [1795-rearrange-products-table.sql](../../solutions/leetcode/1795-rearrange-products-table.sql)

### [Advertiser Status](https://datalemur.com/questions/updated-status)

DataLemur, Hard. Given the advertisers we knew about yesterday and the ones who paid today, work out each advertiser's status today (new, existing, churned or resurrected).

1. An advertiser may be in only one table: a brand new one appears only in today's payments, and a silent one appears only in yesterday's list. A plain join would lose one of those groups.
2. Emulate a full outer join: `LEFT JOIN` from advertisers to payments, `UNION` with `LEFT JOIN` from payments to advertisers. Here `UNION` (not `UNION ALL`) is right, because the users present in both tables would otherwise show up twice.
3. Now each user has a previous status (maybe `NULL`) and a payment (maybe `NULL`).
4. A `CASE` turns that into the new status. The order of the `WHEN`s matters: no payment means churn, a payment plus a previous `CHURN` means resurrect, and a payment with no previous status means new.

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

Solution file: [updated-status.sql](../../solutions/datalemur/updated-status.sql)

## Practice

<!-- practice:start -->
12 problems in this collection use this pattern.

| Problem | Source | Difficulty | Solution | Note |
| --- | --- | --- | --- | --- |
| [Employees With Missing Information](https://leetcode.com/problems/employees-with-missing-information/) | LeetCode 1965 | Easy | [MySQL](../../solutions/leetcode/1965-employees-with-missing-information.sql) | Use NOT IN in both directions to find ids missing from either table, combined with UNION and sorted. |
| [Find Users With Valid E-Mails](https://leetcode.com/problems/find-users-with-valid-e-mails/) | LeetCode 1517 | Easy | [MySQL](../../solutions/leetcode/1517-find-users-with-valid-e-mails.sql) | REGEXP checks the allowed start character, allowed characters and domain, plus a second NOT REGEXP to exclude a stray character. |
| [Fix Names in a Table](https://leetcode.com/problems/fix-names-in-a-table/) | LeetCode 1667 | Easy | [MySQL](../../solutions/leetcode/1667-fix-names-in-a-table.sql) | Combine UPPER on the first character with LOWER on the rest via SUBSTR and CONCAT. |
| [Group Sold Products By The Date](https://leetcode.com/problems/group-sold-products-by-the-date/) | LeetCode 1484 | Easy | [MySQL](../../solutions/leetcode/1484-group-sold-products-by-the-date.sql) | GROUP BY date with COUNT DISTINCT and GROUP_CONCAT DISTINCT with ORDER BY to build a sorted product list. |
| [Invalid Tweets](https://leetcode.com/problems/invalid-tweets/) | LeetCode 1683 | Easy | [MySQL](../../solutions/leetcode/1683-invalid-tweets.sql) | LENGTH in the WHERE clause filters by text size. |
| [Patients With a Condition](https://leetcode.com/problems/patients-with-a-condition/) | LeetCode 1527 | Easy | [MySQL](../../solutions/leetcode/1527-patients-with-a-condition.sql) | LIKE patterns match a code prefix at the start of the text or after a space. |
| [Primary Department for Each Employee](https://leetcode.com/problems/primary-department-for-each-employee/) | LeetCode 1789 | Easy | [MySQL](../../solutions/leetcode/1789-primary-department-for-each-employee.sql) | UNION combines employees with only one department (GROUP BY and HAVING) and rows flagged primary. |
| [Rearrange Products Table](https://leetcode.com/problems/rearrange-products-table/) | LeetCode 1795 | Easy | [MySQL](../../solutions/leetcode/1795-rearrange-products-table.sql) | Unpivot store columns into rows with UNION ALL, one SELECT per column, dropping NULL prices. |
| [Count Salary Categories](https://leetcode.com/problems/count-salary-categories/) | LeetCode 1907 | Medium | [MySQL](../../solutions/leetcode/1907-count-salary-categories.sql) | Three counts for fixed income ranges stacked with UNION, each labelled with a literal category name. |
| [Friend Requests II: Who Has the Most Friends](https://leetcode.com/problems/friend-requests-ii-who-has-the-most-friends/) | LeetCode 602 | Medium | [MySQL](../../solutions/leetcode/0602-friend-requests-ii-who-has-the-most-friends.sql) | Count rows per requester and per accepter, UNION ALL the two counts, sum per id, and take the top one with LIMIT 1. |
| [Movie Rating](https://leetcode.com/problems/movie-rating/) | LeetCode 1341 | Medium | [MySQL](../../solutions/leetcode/1341-movie-rating.sql) | Two CTEs pick the top user by count and top movie by average rating with LIMIT 1, combined using UNION ALL (a date filter is commented out in the first CTE). |
| [Advertiser Status](https://datalemur.com/questions/updated-status) | DataLemur | Hard | [PostgreSQL](../../solutions/datalemur/updated-status.sql) | UNION of two LEFT JOINs emulates a full outer join, then CASE assigns churn, existing, resurrect or new status. |
<!-- practice:end -->

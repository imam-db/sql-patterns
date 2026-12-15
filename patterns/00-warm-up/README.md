# Warm-up

[← All patterns](../../README.md)

Problems that need little more than `SELECT`, `WHERE`, a join or a simple calculation. Good for checking the basics before the pattern chapters.

## Practice

<!-- practice:start -->
11 problems in this collection use this pattern.

| Problem | Source | Difficulty | Solution | Note |
| --- | --- | --- | --- | --- |
| [Compressed Mean](https://datalemur.com/questions/alibaba-compressed-mean) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/alibaba-compressed-mean.sql) | Weighted average: multiply each value by its frequency, sum, divide by the total frequency, cast to decimal and round. |
| [Second Day Confirmation](https://datalemur.com/questions/second-day-confirmation) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/second-day-confirmation.sql) | Join emails to texts and filter on a date difference of one day plus the confirmed action. |
| [Unfinished Parts](https://datalemur.com/questions/tesla-unfinished-parts) | DataLemur | Easy | [PostgreSQL](../../solutions/datalemur/tesla-unfinished-parts.sql) | Filter parts_assembly to rows where finish_date IS NULL. |
| [Article Views I](https://leetcode.com/problems/article-views-i/) | LeetCode 1148 | Easy | [MySQL](../../solutions/leetcode/1148-article-views-i.sql) | Plain WHERE comparing two columns in the same row, with DISTINCT and ORDER BY. |
| [Big Countries](https://leetcode.com/problems/big-countries/) | LeetCode 595 | Easy | [MySQL](../../solutions/leetcode/0595-big-countries.sql) | Plain SELECT with an OR condition on two columns. |
| [Combine Two Tables](https://leetcode.com/problems/combine-two-tables/) | LeetCode 175 | Easy | [MySQL](../../solutions/leetcode/0175-combine-two-tables.sql) | LEFT JOIN keeps every row from the main table even when the lookup table has no match. |
| [Find Customer Referee](https://leetcode.com/problems/find-customer-referee/) | LeetCode 584 | Easy | [MySQL](../../solutions/leetcode/0584-find-customer-referee.sql) | Simple WHERE filter that also handles NULL explicitly, since a plain not-equal test drops NULL rows. |
| [Not Boring Movies](https://leetcode.com/problems/not-boring-movies/) | LeetCode 620 | Easy | [MySQL](../../solutions/leetcode/0620-not-boring-movies.sql) | Plain WHERE using MOD for odd ids and a not-equal text check, sorted by rating. |
| [Product Sales Analysis I](https://leetcode.com/problems/product-sales-analysis-i/) | LeetCode 1068 | Easy | [MySQL](../../solutions/leetcode/1068-product-sales-analysis-i.sql) | Simple INNER JOIN between two tables to pull in the product name. |
| [Recyclable and Low Fat Products](https://leetcode.com/problems/recyclable-and-low-fat-products/) | LeetCode 1757 | Easy | [MySQL](../../solutions/leetcode/1757-recyclable-and-low-fat-products.sql) | Simple WHERE with two AND conditions. |
| [Replace Employee ID With The Unique Identifier](https://leetcode.com/problems/replace-employee-id-with-the-unique-identifier/) | LeetCode 1378 | Easy | [MySQL](../../solutions/leetcode/1378-replace-employee-id-with-the-unique-identifier.sql) | LEFT JOIN keeps every employee even when no mapped identifier exists. |
<!-- practice:end -->

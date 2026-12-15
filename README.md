# SQL Patterns

**Recognise the pattern, then write the query.** A guide to the ten patterns behind most SQL interview problems,
with 129 worked solutions from LeetCode and DataLemur sorted by the pattern they use.

Most SQL interview problems are the same few ideas wearing different tables: *top 3 per group*, *users who never
did X*, *compare with last month*, *running total*. Each chapter below explains one idea on small made-up tables,
gives a template you can adapt, lists the traps, and walks through real problems step by step. Then it points you
to every problem in this collection that uses it.

## How to use it

1. Pick a chapter and read **When to reach for it** and **The idea**.
2. Open a problem from the chapter's **Practice** table on LeetCode or DataLemur and try it yourself first.
3. Compare with the solution here. Every solution file says which patterns it uses and has a one-line note on the approach.

The problems themselves are not copied here. Each one links to its original page, where you can read it and run
your query against the real data.

## Patterns

<!-- overview:start -->
| # | Chapter | Problems |
| --- | --- | --- |
| 00 | [Warm-up](patterns/00-warm-up/README.md) | 11 |
| 01 | [Aggregation and HAVING](patterns/01-aggregation/README.md) | 63 |
| 02 | [CASE: conditional logic and pivoting](patterns/02-case/README.md) | 23 |
| 03 | [Anti-joins: finding what's missing](patterns/03-anti-joins/README.md) | 9 |
| 04 | [Self-joins: comparing rows of one table](patterns/04-self-joins/README.md) | 10 |
| 05 | [Subqueries and CTEs: one step at a time](patterns/05-subqueries-and-ctes/README.md) | 25 |
| 06 | [Ranking windows: top-N per group](patterns/06-ranking-windows/README.md) | 17 |
| 07 | [LAG and LEAD: compare with the previous row](patterns/07-lag-lead/README.md) | 9 |
| 08 | [Running totals and moving averages](patterns/08-running-totals/README.md) | 3 |
| 09 | [Dates and time buckets](patterns/09-dates/README.md) | 13 |
| 10 | [Strings and set operations](patterns/10-strings-and-sets/README.md) | 12 |

| Source | Easy | Medium | Hard | Total |
| --- | --- | --- | --- | --- |
| DataLemur | 21 | 19 | 11 | 51 |
| LeetCode | 52 | 23 | 3 | 78 |
| **All** | 73 | 42 | 14 | **129** |
<!-- overview:end -->

## Solutions

- `solutions/leetcode/`: LeetCode Database problems, written for **MySQL**
- `solutions/datalemur/`: DataLemur problems, written for **PostgreSQL**

Each file starts with a short header (title, link, difficulty, dialect, patterns, note), followed by the query. The
tables above and in every chapter are generated from those headers by `scripts/build_index.py`.

## Contributing

Found a cleaner query, a wrong note, or a problem filed under the wrong pattern? Issues and pull requests are
welcome. To add a solution:

1. Add one file under `solutions/` with the same header.
2. Run `python scripts/build_index.py`.
3. Add a line to `CHANGELOG.md`.

Please link to problems rather than copying their text or data.

## Background

These solutions were first collected in two separate repositories, a LeetCode dump made with LeetHub in 2023
and DataLemur solutions from 2024. This repo merges them and reorganises them by pattern. See
[docs/adr/0001](docs/adr/0001-merge-into-one-repo.md).

## License

The SQL in `solutions/` and `scripts/` is under the [MIT License](LICENSE). The written guide in `patterns/` and
the docs are under [CC BY 4.0](LICENSE-docs). Problem statements belong to LeetCode and DataLemur and are only linked.

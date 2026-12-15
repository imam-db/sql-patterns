# Changelog

All notable changes to **sql-patterns**, newest first. Every change adds a line here in the same commit or PR.

| Date | Change | Spec / ADR |
| --- | --- | --- |
| 2026-12-15 | Fix the queries flagged as known issues in v1 | [roadmap](docs/roadmap.md) |
| 2026-12-15 | v1: 129 solutions sorted into ten pattern chapters, generated index, project docs | [spec v1](docs/specs/v1.md), [ADR 0001–0004](docs/adr/README.md) |

## 2026-12-15: fix flagged queries

### Fixed
- `LAG`/`LEAD` now have an `ORDER BY` inside `OVER()`, so "the previous row" is well defined: `datalemur/yoy-growth-rate.sql`, `datalemur/user-retention.sql`, `datalemur/repeated-payments.sql`, `datalemur/long-calls-growth.sql`, `leetcode/0626-exchange-seats.sql`.
- `datalemur/user-retention.sql` compares whole months with `DATE_TRUNC` and filters July 2022, so months from other years no longer count.
- `datalemur/long-calls-growth.sql` counts calls longer than 300 seconds (`> 300`, it was `>= 300`), as the task defines a long call.
- `datalemur/sql-histogram-tweets.sql` now counts each user's tweets in 2022 and buckets by that count. It used to bucket by the first digit of `user_id`.
- `datalemur/frequently-purchased-pairs.sql` counts distinct product pairs, not pair rows. Chapter 04 is updated to match.

### Changed
- Notes for `datalemur/user-retention.sql` and `datalemur/prime-warehouse-storage.sql` now say that July 2022 and the 500,000 sq ft capacity come from the task. These values were flagged as hardcoded, but they are not bugs.
- Removed leftover commented-out lines from `leetcode/1581-…` and `datalemur/prime-warehouse-storage.sql`.

All fixed queries were run in DuckDB on small made-up tables, with rows inserted out of order. They were not run against the original sites' data.

## 2026-12-15: v1

### Added
- 129 solutions moved from `leetcode_puzzle` (78, MySQL) and `datalemur-solutions` (51, PostgreSQL) into `solutions/`, one file per problem. Each file has a header with the title, source, link, difficulty, dialect, patterns and a one-line note on the approach.
- Ten pattern chapters in `patterns/`, plus a warm-up list. Each chapter has "When to reach for it", "The idea" (on made-up warung tables), "Template", "Pitfalls", 2–3 worked examples and a generated practice table.
- `scripts/build_index.py`, which regenerates the practice tables and the README overview from the solution headers. `--check` runs in CI (`.github/workflows/check.yml`).
- Docs: ADRs 0001 (merge into one repo), 0002 (link, don't copy problems), 0003 (English only) and 0004 (MIT plus CC BY 4.0), the roadmap, the docs map, and `CLAUDE.md`.
- Licences: `LICENSE` (MIT, for the SQL and scripts) and `LICENSE-docs` (CC BY 4.0, for the written guide).

### Changed
- The queries are unchanged from the old repos, except that LeetHub's "Write your MySQL query statement below" comment line was dropped and a trailing `;` was added where it was missing.

### Removed
- All copied problem statements, table schemas and sample data from the old repos. Problems are now linked, not copied (ADR 0002).

### Known issues
These are flagged in each file's note. The queries were left as they were accepted at the time, and fixes are on the roadmap.
- `LAG`/`LEAD` used without `ORDER BY` inside `OVER()`, so "previous row" is not guaranteed: `datalemur/yoy-growth-rate.sql`, `datalemur/user-retention.sql`, `datalemur/repeated-payments.sql`, `datalemur/long-calls-growth.sql`, `leetcode/0626-exchange-seats.sql`.
- `datalemur/sql-histogram-tweets.sql` buckets users by the first digit of `user_id`, not by tweet count.
- `datalemur/frequently-purchased-pairs.sql` may count a repeated pair more than once. Check it against the problem.
- Hard-coded values: the month in `datalemur/user-retention.sql` and the capacity in `datalemur/prime-warehouse-storage.sql`.

# 0002. Link to problems, never copy them

- Status: Accepted
- Date: 2026-12-15

## Context

LeetHub writes each problem's full statement, table definitions and examples into a `README.md` next to the
solution, and the DataLemur solutions copied the question text and sample tables by hand. That content belongs to
LeetCode and DataLemur. Their terms do not allow it to be republished, and a public learning repo should not depend
on it.

## Decision

The repo contains only our own work:

- Each solution file carries a header with the title, the source, a **link** to the original problem, the difficulty, the dialect, the patterns, and a one-line note in our own words. After that comes our query.
- Chapters describe a problem in our own words, in one or two sentences, when they use it as a worked example.
- Every explanatory example runs on small, made-up tables.
- No problem statements, table schemas, sample rows or expected outputs are copied, and we don't reproduce premium problems at all.

## Options considered

- **Keep the copied statements, as most LeetHub repos do.** Rejected. It's the copyright problem this repo exists to fix.
- **Rewrite every problem statement in our own words.** Too much work, and it risks being a close paraphrase. A link is clearer.

## Consequences

- Readers need the original site to read a problem and run their query against its data.
- We can't test the solutions in CI without the original data. They were accepted by the sites when written, and fixes come from readers.
- Pull requests that paste problem text are asked to replace it with a link (see the README's Contributing section).

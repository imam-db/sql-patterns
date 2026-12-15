# sql-patterns

A public, English-language guide to the SQL patterns behind interview problems, with 129 solutions from LeetCode (MySQL) and DataLemur (PostgreSQL).

## Layout

- `solutions/<site>/*.sql`: one file per problem, with a header (Title, Source, Link, Difficulty, Dialect, Patterns, Note) and then the query.
- `patterns/NN-name/README.md`: one chapter per pattern. The Practice table between `<!-- practice:start/end -->` is generated, so don't edit it by hand.
- `scripts/build_index.py`: regenerates the chapter tables and the README overview. `--check` is what CI runs.

## Rules

- Never copy problem statements, table schemas or sample data from LeetCode or DataLemur. Link instead (ADR 0002).
- Every committed change updates `CHANGELOG.md` in the same commit or PR.
- Decisions that are hard to change get a new ADR in `docs/adr/`. Accepted ADRs are not edited; a new ADR supersedes them.
- Medium or larger features get a spec in `docs/specs/` first, and their status goes in `docs/roadmap.md`.
- This is a public repo: don't add a `Co-Authored-By: Claude` trailer to commits.

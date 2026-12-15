# Docs

| Document | What it holds |
| --- | --- |
| [../CHANGELOG.md](../CHANGELOG.md) | **What** changed, newest first |
| [adr/](adr/README.md) | **Why** the big decisions were made |
| [specs/](specs/v1.md) | Technical specs, written before the work starts |
| [roadmap.md](roadmap.md) | What is planned and its status |

## Workflow

1. A medium or larger change starts with a spec in `docs/specs/`.
2. A decision that would be hard to undo gets an ADR.
3. Every change updates `CHANGELOG.md` in the same commit or PR.
4. After adding or editing a solution, run `python scripts/build_index.py`. CI runs it with `--check`.

# 0004. MIT for code, CC BY 4.0 for the written guide

- Status: Accepted
- Date: 2026-12-15

## Context

The repo mixes two kinds of work: SQL queries and a Python script, and a written guide made of chapters, notes and
docs. Software licences fit prose poorly, and the old repos had no licence at all. Without one, others may not
legally reuse anything.

## Decision

- `solutions/` and `scripts/` are under the **MIT License** (`LICENSE`).
- `patterns/`, `README.md` and `docs/` are under **CC BY 4.0** (`LICENSE-docs`), so anyone can reuse them with credit.
- Problem statements are not ours and are not in the repo (ADR 0002).

## Options considered

- **MIT for everything.** It's common, but awkward for prose.
- **CC BY-SA or CC BY-NC.** These would limit reuse by schools, bootcamps and companies, and we want the guide shared widely.
- **No licence.** Rejected, because nobody could reuse the material.

## Consequences

- Two licence files to keep. The README's License section says which applies where.

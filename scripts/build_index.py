#!/usr/bin/env python3
"""Rebuild the practice tables in every chapter and the overview in README.md from the solution headers.

Every file in solutions/ starts with a header like:

    -- Title: Department Top Three Salaries
    -- Source: LeetCode 185
    -- Link: https://leetcode.com/problems/department-top-three-salaries/
    -- Difficulty: Hard
    -- Dialect: MySQL
    -- Patterns: ranking, cte
    -- Note: Rank salaries per department with DENSE_RANK, keep ranks 1-3.

Usage:
    python scripts/build_index.py           # rewrite the tables
    python scripts/build_index.py --check   # fail if a table is stale or a header is incomplete
"""
from __future__ import annotations

import re
import sys
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FIELDS = ["Title", "Source", "Link", "Difficulty", "Dialect", "Patterns", "Note"]
DIFFICULTIES = ["Easy", "Medium", "Hard"]
DIALECTS = {"MySQL", "PostgreSQL"}

# pattern id -> (chapter folder, chapter title)
CHAPTERS = {
    "warm-up": ("00-warm-up", "Warm-up"),
    "aggregation": ("01-aggregation", "Aggregation and HAVING"),
    "case": ("02-case", "CASE: conditional logic and pivoting"),
    "anti-join": ("03-anti-joins", "Anti-joins: finding what's missing"),
    "self-join": ("04-self-joins", "Self-joins: comparing rows of one table"),
    "cte": ("05-subqueries-and-ctes", "Subqueries and CTEs: one step at a time"),
    "ranking": ("06-ranking-windows", "Ranking windows: top-N per group"),
    "offset": ("07-lag-lead", "LAG and LEAD: compare with the previous row"),
    "running": ("08-running-totals", "Running totals and moving averages"),
    "dates": ("09-dates", "Dates and time buckets"),
    "strings-sets": ("10-strings-and-sets", "Strings and set operations"),
}


@dataclass
class Solution:
    path: Path
    title: str
    source: str
    link: str
    difficulty: str
    dialect: str
    patterns: list[str]
    note: str

    @property
    def site(self) -> str:
        return self.source.split()[0]


def read_solutions() -> tuple[list[Solution], list[str]]:
    solutions, errors = [], []
    for path in sorted((ROOT / "solutions").glob("*/*.sql")):
        rel = path.relative_to(ROOT).as_posix()
        header = {}
        for line in path.read_text(encoding="utf-8").splitlines():
            m = re.match(r"--\s*(\w+):\s*(.*)$", line)
            if not m:
                break
            header[m.group(1)] = m.group(2).strip()
        missing = [f for f in FIELDS if not header.get(f)]
        if missing:
            errors.append(f"{rel}: missing {', '.join(missing)}")
            continue
        patterns = [p.strip() for p in header["Patterns"].split(",") if p.strip()]
        bad = [p for p in patterns if p not in CHAPTERS]
        if bad:
            errors.append(f"{rel}: unknown pattern {', '.join(bad)}")
        if header["Difficulty"] not in DIFFICULTIES:
            errors.append(f"{rel}: difficulty must be one of {DIFFICULTIES}")
        if header["Dialect"] not in DIALECTS:
            errors.append(f"{rel}: dialect must be one of {sorted(DIALECTS)}")
        if not header["Link"].startswith("https://"):
            errors.append(f"{rel}: link must be https")
        if header["Note"].upper().startswith("TODO"):
            errors.append(f"{rel}: note is still TODO")
        solutions.append(Solution(path, header["Title"], header["Source"], header["Link"], header["Difficulty"],
                                  header["Dialect"], patterns, header["Note"]))
    return solutions, errors


def practice_table(solutions: list[Solution], pattern: str) -> str:
    rows = [s for s in solutions if pattern in s.patterns]
    rows.sort(key=lambda s: (DIFFICULTIES.index(s.difficulty), s.site, s.title.lower()))
    lines = [f"{len(rows)} problems in this collection use this pattern.", "",
             "| Problem | Source | Difficulty | Solution | Note |", "| --- | --- | --- | --- | --- |"]
    for s in rows:
        sol = Path("../..", s.path.relative_to(ROOT)).as_posix()
        lines.append(f"| [{s.title}]({s.link}) | {s.source} | {s.difficulty} | [{s.dialect}]({sol}) | {s.note} |")
    return "\n".join(lines)


def overview(solutions: list[Solution]) -> str:
    lines = ["| # | Chapter | Problems |", "| --- | --- | --- |"]
    for pattern, (folder, title) in CHAPTERS.items():
        n = sum(pattern in s.patterns for s in solutions)
        lines.append(f"| {folder[:2]} | [{title}](patterns/{folder}/README.md) | {n} |")
    lines.append("")
    by = {}
    for s in solutions:
        by.setdefault(s.site, {}).setdefault(s.difficulty, 0)
        by[s.site][s.difficulty] += 1
    lines += ["| Source | Easy | Medium | Hard | Total |", "| --- | --- | --- | --- | --- |"]
    for site in sorted(by):
        d = by[site]
        lines.append(f"| {site} | " + " | ".join(str(d.get(x, 0)) for x in DIFFICULTIES) + f" | {sum(d.values())} |")
    total = {x: sum(by[s].get(x, 0) for s in by) for x in DIFFICULTIES}
    lines.append("| **All** | " + " | ".join(str(total[x]) for x in DIFFICULTIES) + f" | **{len(solutions)}** |")
    return "\n".join(lines)


def replace_block(text: str, name: str, content: str, where: str) -> str:
    pattern = re.compile(rf"(<!-- {name}:start -->\n).*?(<!-- {name}:end -->)", re.S)
    if not pattern.search(text):
        raise SystemExit(f"{where}: markers <!-- {name}:start --> / <!-- {name}:end --> not found")
    return pattern.sub(lambda m: m.group(1) + content + "\n" + m.group(2), text)


def main() -> int:
    check = "--check" in sys.argv[1:]
    solutions, errors = read_solutions()
    targets = {ROOT / "README.md": ("overview", overview(solutions))}
    for pattern, (folder, _) in CHAPTERS.items():
        targets[ROOT / "patterns" / folder / "README.md"] = ("practice", practice_table(solutions, pattern))
    stale = []
    for path, (name, content) in targets.items():
        old = path.read_text(encoding="utf-8")
        new = replace_block(old, name, content, path.relative_to(ROOT).as_posix())
        if new != old:
            stale.append(path.relative_to(ROOT).as_posix())
            if not check:
                path.write_text(new, encoding="utf-8", newline="\n")
    for e in errors:
        print("error:", e)
    if check and stale:
        print("stale (run python scripts/build_index.py):", ", ".join(stale))
    if not check:
        print(f"{len(solutions)} solutions; updated {len(stale)} file(s)")
    return 1 if errors or (check and stale) else 0


if __name__ == "__main__":
    sys.exit(main())

# 0003. Write the guide in English only

- Status: Accepted
- Date: 2026-12-15

## Context

The author's other learning repos, such as `ml-algo`, are bilingual English/Indonesian. SQL interview preparation
is a global topic, the problems are in English on both sites, and keeping two languages in sync doubles the work on
every chapter.

## Decision

Write the chapters, notes and project docs in English only. Example data may still have an Indonesian flavour,
such as a warung's orders or customers named Ani and Budi.

## Options considered

- **English and Indonesian, like `ml-algo`.** Rejected for v1 because it doubles the upkeep.
- **Indonesian only.** Rejected. Fewer competing guides, but a much smaller audience for an English-language topic.

## Consequences

- Upkeep stays lower, and the guide reaches the widest audience.
- An Indonesian translation stays on the roadmap as a possible later addition. If it happens, it needs a new ADR that supersedes this one.

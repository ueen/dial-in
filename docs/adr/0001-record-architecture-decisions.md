# 1. Record architecture decisions

Date: 2026-11-27 · Status: accepted

## Context
The app is meant to grow (sync, accounts, more brew methods, community recipes). Choices made now
should stay understandable later.

## Decision
We keep lightweight ADRs in `docs/adr/NNNN-title.md`: context, decision, consequences. A superseded ADR
is kept and marked as superseded.

## Consequences
Every non-obvious choice (package, pattern, trade-off) gets a short ADR in the PR that introduces it.

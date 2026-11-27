# 5. Golden tests with alchemist

Date: 2026-11-27 · Status: accepted

## Context
The look is the product (the dial, the chunky cards). Visual regressions must be caught, but
pixel-exact text rendering differs between macOS and Linux CI.

## Decision
Use **alchemist**. Each golden test produces:
- a **CI golden** (`goldens/ci/`): text drawn as blocks, shadows simplified, stable across OSes,
  committed and checked on CI;
- a **platform golden** (`goldens/macos/`): real fonts for human review, generated locally only and
  gitignored. These are skipped when the `CI` environment variable is set.

## Consequences
Update goldens with `flutter test --update-goldens` after intended visual changes, and review the
PNG diff in the PR.

# 4. Bundled fonts and flavors via --dart-define

Date: 2026-11-27 · Status: accepted

## Context
The brand uses Bricolage Grotesque (display) and Inter (body). The app must work offline, and golden
tests must render the same everywhere. We also need dev/prod flavors from day one.

## Decision
- Fonts are **bundled** as TTF assets (OFL licences included) instead of fetched at runtime with
  `google_fonts`.
- Flavors use `--dart-define-from-file=config/<flavor>.json`, read through `String.fromEnvironment`.
  No native flavor setup (product flavors / schemes) yet; add it when separate store IDs are needed.

## Consequences
Fonts work offline and in tests. To switch flavor you only pass a different config file.

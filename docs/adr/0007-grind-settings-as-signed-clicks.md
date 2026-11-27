# 7. Grind settings are stored as signed clicks from zero

Date: 2026-11-27 · Status: accepted

## Context
Grinders print big numbers with sub-steps (`2.1`), can turn several times (`(1) 2.1`), and can go
below zero (`−9.2`, `−(1) 9.2`). Storing the reading, or a float, makes maths and comparisons fragile.

## Decision
Store one signed integer: **clicks from the zero mark**. `GrinderScale` (pure Dart) converts in both
directions: `read(clicks)` → `GrindReading` → `format()`, and `clicksOf(reading)`. "Sub-steps" means the
number of clicks from one number to the next (owner decision, CLAUDE.md §12). The number in brackets
counts completed turns in either direction (§13).

## Consequences
Suggestions, "± n clicks" fixes and the dial widget all work on integers. Changing a grinder's scale
reinterprets existing clicks, so `Grinder.fitToScale` clamps the dial's stored position. The conversion has
round-trip unit tests that cover negative values and turn boundaries.

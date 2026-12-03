# 10. Ticks: positions between clicks for continuous grinders

Date: 2026-12-03 · Status: accepted

## Context
Most electric grinders have stepless adjustment, so they can sit between two marks, while most hand
grinders click into place (CLAUDE.md §16.2). ADR 0007 stores whole clicks, so it cannot represent
"a bit past 2.1".

## Decision
A position is a signed integer of **ticks**: `GrinderScale.ticksPerClick = 10` ticks per click.
- `GrinderScale.continuous` (the default) keeps any tick; a **stepped** grinder `snap`s to whole clicks.
- The display goes down to the click only. A position between clicks gets a trailing dot (`2.1·`),
  like a dotted note that is a bit longer but does not reach the next one.
- Schema v5 multiplied existing positions and saved settings by 10, so readings stay the same.
- The domain maths (suggestions, roast shift, grind guess, Taste & Fix steps) works in ticks and snaps
  to the grinder at the end.

## Consequences
The dial and the readout share one integer type, as in ADR 0007, with 10× resolution. Switching a
grinder from continuous to stepped snaps its position but leaves saved history untouched.

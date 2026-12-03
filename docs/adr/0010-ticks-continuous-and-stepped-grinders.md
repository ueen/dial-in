# 10. Ticks: positions between clicks for continuous grinders

Date: 2026-12-03 · Status: accepted (revised the same day: 10 → 4 ticks, magnetic clicks)

## Context
Most electric grinders have stepless adjustment, so they can sit between two marks, while most hand
grinders click into place (CLAUDE.md §16.2). ADR 0007 stores whole clicks, so it cannot represent
"a bit past 2.1".

## Decision
A position is a signed integer of **ticks**: `GrinderScale.ticksPerClick = 4` ticks per click.
- `GrinderScale.continuous` (the default) keeps any tick; a **stepped** grinder `snap`s to whole clicks.
- Between two clicks there are three positions, shown as `2.1¼`, `2.1½` and `2.1¾`: "close to a
  click" or "truly between". The first version used 10 ticks and a trailing dot (`2.1·`); in use,
  that resolution was finer than anyone can set or repeat on a real grinder.
- The wheel is **magnetic**: near a click (15 % of a click on each side) it holds on the click, and
  the rest of the way is spread over the in-between positions. The haptic tick fires on whole clicks.
- Schema v5 multiplied existing positions and saved settings by 10, and v6 scaled them by 0.4
  (rounded), so readings stay the same.
- The domain maths (suggestions, roast shift, grind guess, Taste & Fix steps) works in ticks and snaps
  to the grinder at the end.

## Consequences
The dial and the readout share one integer type, as in ADR 0007, with 4× resolution. Switching a
grinder from continuous to stepped snaps its position but leaves saved history untouched.

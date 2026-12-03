# 12. Taste & Fix gives directions, not amounts; the filter table checked

Date: 2026-12-04 · Status: accepted

## Context
Taste & Fix used to show amounts next to yield and water fixes (`+4–6 g`, `Ratio −1`). The owner asked for the
direction only. The owner also asked whether the filter table (§16.7) holds up for filter coffee or is
espresso advice in disguise.

## Decision
- Yield (espresso) and water (filter) fixes say only which way to go: "a little more water for the same
  coffee", "stop the shot a little earlier". `FixSize` is gone, so the two "longer yield" cells and the two
  "more water" cells give the same advice.
- The grind fix keeps its computed setting (`2.2 → 2.1`, one click per step, adjustable), because §16.7 makes
  it the one computed value and the step is the grinder's smallest change.
- The filter table stays as approved. The check against brewing sources:
  - **Grind moves extraction.** Finer for sour, coarser for bitter is the common pour-over advice. In a
    pour-over, a finer grind also slows the drawdown, so it adds contact time. The cell tips (`alsoStronger`,
    `alsoWeaker`) cover the side effect on strength.
  - **Water moves strength.** Strength ≈ extraction × (coffee ÷ water). In percolation, more water per gram also
    raises extraction a little, which suits "sour + strong → more water" and "bitter + weak → less water".
    In immersion (AeroPress) the equilibrium extraction barely depends on the ratio (Liang et al., 2021),
    so water there is mainly a strength lever. The advice still points the right way.
  - **Temperature is secondary.** It stays a tip, never the one change.
  - **Sour and bitter at once** means uneven extraction in filter as well, but the fixes are different from
    espresso: wet the whole bed in the bloom, swirl, pour gently and evenly, and check the grinder for fines.
    There is no tamping and no puck prep. That is the `evenBed` fix.
  - **Espresso-only:** yield in grams, and puck prep or tamping. Neither appears in the filter table.

## Consequences
- The grid cells and the result card are shorter. The arrow badges carry the direction.
- AeroPress sourness may need a longer steep, which a fixed-grid fix does not offer. If owners ask for it, add a
  per-dripper tip.

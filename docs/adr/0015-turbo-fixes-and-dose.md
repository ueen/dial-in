# 15. Turbo fixes, dose as a lever, the fix's source

Date: 2026-12-11 · Status: accepted

## Context
Owner round on Taste & Fix: what flow and dose mean for the advice, whether the advice knows turbo shots
and filter recipes, whether espresso and filter can share one grind, and whether drawdown can be a filter
cue. Temperature, preinfusion and water stay out of scope (minor levers, no follow-up).

## Decision
- **Turbo has its own fixes.** A shot is a turbo when its ratio is the turbo preset's (1:3) and its shot
  time, if timed, is at most 20 s (`EspressoPreset.of`); a slow 1:3 is a plain long shot. For turbo, sour +
  silky runs **longer first** (yield +5 g) instead of finer, and sour + watery still goes finer with a
  warning. Past a point, finer clogs a fast, coarse shot and extracts *less* (Cameron et al. 2020,
  *Matter* 2:631). Every other cell follows the cheat sheet.
- **The fix card names its table:** "Espresso", "Espresso · Turbo/Lungo/Ristretto", or
  "Filter · <recipe title>", instead of "The fix".
- **Dose is a secondary extraction lever, never the fix.** At a fixed ratio and grind, more dose makes a
  deeper puck or bed: more resistance, slower flow, longer contact, so a little more extraction (and, for
  espresso, body), like a notch finer; less dose runs faster and extracts a little less, like a notch
  coarser, and a very shallow bed channels more easily. The effect is smaller and less predictable than
  grind, so it never replaces the one fix per cup. Where a cell's cup is mostly about body (thick or
  watery, strong or weak), the card offers it as a dashed "Or: More dose / Less dose" chip that swaps the
  card to it; for espresso the next shot's In · Ratio · Out comes prefilled and every edit is kept for the
  bean (`EspressoPlan`, Brew's custom chip), so there is no keep button. (Owner round 2026-12-11, after
  Barista Hustle's piece on bed depth when scaling the dose.)
- **The grid's tint follows the SCA flavour map:** sour and bitter are loudest in the strong cup and fade
  towards the weak one. The weak, under-extracted filter cell reads "Thin and flat", as on the chart.
- **Flow is a cue, not a target.** Shot time and drawdown are symptoms of bed resistance; taste decides.
- **Espresso and filter stay separate** for suggestions, the shotgun plot and fixes (particle sizes differ
  about 3×). The grind step (`fixStepClicks`) is still per grinder; filter may want larger steps later.

- **Drawdown lives in the guide.** After the last step the guide keeps its clock running ("draining")
  until a blue **Drained** tap, the only way to Finish; leaving the screen then counts as drained now, and
  after 5 minutes the tap is taken as forgotten. The drawdown is shown as fast / on time / slow against the
  recipe's total, with ±15 s counting as on time (`Drawdown.of`): the exact second matters less than the
  band, since the recipe's time was set for other beans. When a good brew of the same recipe exists, its
  drawdown is shown as "your sweet spot", the target that matters. Taste & Fix stays free of it.

## Consequences
- Presets stay derived from the ratio (no schema change); the turbo check also needs the shot time.
- Drained is a tap, not a correction chip: an early or late tap is only a few seconds off the band.

# 9. Guessing a grind for a new dose and ratio

Date: 2026-12-03 · Status: accepted

## Context
The owner wants Brew to guess a grind when the recipe changes, for example from a good double at
17 g → 34 g to a single at 9 g (CLAUDE.md §16.6). We could not find a published, grinder-independent
formula. Here is what the research shows:

- Dose and grind are not linear. A deeper puck offers more resistance, so a bigger dose needs a coarser
  grind to keep the shot time, and a smaller dose needs a finer one. In Barista Hustle's tests on bed
  depth, the extraction stayed about the same when the dose went up and the grind was opened to
  hold the time.
  ([Barista Hustle](https://www.baristahustle.com/what-effect-does-bed-depth-have-when-increasing-your-dose-to-make-more-espresso/),
  [Coffee Solutions](https://coffeesolutionsinc.com/adjusting-grind-size-and-dose-to-refine-espresso-shot-timing/))
- Flow through the puck follows Darcy's law: flow ∝ permeability / bed depth. Permeability rises
  roughly with the square of the particle size (Kozeny–Carman), so holding the flow at depth × k needs
  a particle size of about √k.
  ([PMC10920694](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10920694/))
- The particle size is close to linear in the burr gap over the espresso range, but the offset and
  slope differ for every grinder and burr set.
  ([Coffee ad Astra, 300 PSDs of 24 grinders](https://coffeeadastra.com/2023/09/21/what-i-learned-from-analyzing-300-particle-size-distributions-for-24-espresso-grinders/))
- A longer ratio pushes more water at the same flow rate, so the shot runs longer. To keep the time,
  the grind opens a little, but much less than for the dose, because fines migration and puck erosion
  dominate late in the shot.

## Decision
`guessGrind` (pure Dart, `lib/domain/brew/grind_guess.dart`) works on the **gap**, the distance from
the dial's fine end in ticks (ADR 0010):

```
gap_new = gap_ref × (dose_new / dose_ref)^0.5 × (ratio_new / ratio_ref)^0.25
```

- The reference is the newest **good** espresso shot (after Finish or Sweet spot) of this bean on this
  grinder.
- **Learned:** once two or more good shots have different doses, each shot is moved to the new ratio
  with the model and we fit `ticks = a + b·ln(dose)`. That line replaces the model's dose term. The fit
  is only used when a bigger dose grinds coarser; otherwise it is treated as noise.
- Without a good shot, at the fine end, or with an unchanged recipe, there is no guess.
- The result is snapped to the grinder (stepped or continuous), shown as a suggestion with its source,
  and applied only when the user taps Set.

## Consequences
The exponents are damped estimates: the dial's zero is not true burr contact, and the puck also
changes with basket size. One good shot gives a starting point, not an answer, and the learned fit
takes over as the user logs real shots. The same model can serve filter in Phase 6, with bed depth
replaced by the dose and the ratio exponent set closer to 0.

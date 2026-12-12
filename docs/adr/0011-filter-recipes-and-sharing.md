# 11. Filter recipes, the brew guide, and sharing without a backend

Date: 2026-12-03 · Status: accepted

## Context
Phase 6 adds pour-over brewing (CLAUDE.md §6.2). Users need to:
- follow a recipe of timed pours;
- build recipes quickly and edit every step;
- share recipes with people who may not have the app.

The guide has to stay right when the app is in the background. v1 has no backend and no accounts (§8).

## Decision
**Model.** `FilterRecipe` is a pure Dart value:
- a dripper;
- the dose in tenths of a gram, the water in whole grams and the water temperature;
- a finish time;
- a list of `Pour`s (`atSeconds`, cumulative `toGrams`, `PourKind`, optional note).

The ratio is not stored: it is computed when needed (grind guess, brew log). Editing the coffee keeps the water; editing the water scales the pours. Templates use the source recipes' exact amounts. The factories keep the pours tidy: sorted, capped at the total, and with the last water pour ending at the total. `FilterRecipe.planned` is the quick builder: bloom ×N for M s, then P equal pulses every I s. `FilterTemplate` gives starting points per dripper, adjusted for the roast band.

**Guide.** `GuideState.of(recipe, elapsed)` is a pure function of the elapsed time. It returns the phase (ready / waiting / step / drawdown / done), the step index and the step progress. The elapsed time comes from `ShotTimer`, which stores the start timestamp, so the guide does not count ticks. Behaviour while the guide runs:
- The UI repaints every 100 ms and may miss ticks without consequence.
- `FilterController` notices index changes and fires `BrewCues`: a chime with `audioplayers` and a haptic, and `wakelock_plus` keeps the screen on while the guide runs.
- `BrewCues` sits behind an interface, so tests use a fake. Chimes play only while Brew is on screen.

**Storage.** Saved recipes go in Drift table `filter_recipes` (schema 8), stored as their share code (below). The library and the share format therefore cannot drift apart. A filter brew is saved like an espresso brew, with Finish marking the grind good.

**Sharing.** `RecipeCodec` serialises a recipe to compact JSON with short keys and a version field `v`, then encodes it as base64url without padding. The same payload travels three ways:
- **Link:** `dialin://r/<payload>` in the apps, `<web app>/#/r/<payload>` on the web, or `SHARE_BASE` from the dart-defines when a hosted address exists.
- **QR code:** the link, rendered with `qr_flutter` and scanned with `flutter_zxing` (zxing-cpp, bundled; it replaced `mobile_scanner`'s ML Kit in 0.8.2: the arm64 APK went from 15.7 to 12.7 MB, and the web scans offline).
- **Plain text:** the readable steps, with the link at the end.

`RecipeCodec.parse` finds a payload in any pasted text. go_router shows `/r/:payload` as `SharedRecipeScreen`. A redirect maps the `/<payload>` that `dialin://r/<payload>` becomes on Android and iOS. Android declares the scheme in an intent-filter, and iOS in `CFBundleURLTypes`.

## Consequences
- There is no server, cost or privacy concern: the whole recipe is in the link. Links are long (about 200–400 characters), which is fine for QR codes and messengers.
- A `dialin://` link opens only where the app is installed. A web host (`SHARE_BASE`) would make links open in any browser. That needs hosting the PWA, which is a later decision.
- The codec is versioned, so future fields can be added without breaking old links. Unknown or invalid payloads are rejected and never half-imported.
- Recipes are immutable values with tests in `test/domain/brew/`, so a community library or cloud sync can store the same code later.

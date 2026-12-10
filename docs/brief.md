# Dial In: original brief and decision log

> Archive. The current, consolidated brief is CLAUDE.md. This file keeps the
> original plan and every owner round as it was decided, for reference only.


> **For Claude Code:** You are the lead engineer, and the user is the product owner.
> **Before writing any code, ask the open questions in §10** (AskUserQuestion, max 4 per round, recommended option first).
> After that, use your own judgment on details. Build in the phases in §9, commit per phase, and show the owner
> a running build (web or emulator) at the end of each phase so they can steer.

---

## 0. Kickoff prompt (paste into a new Claude Code session on the MacBook)

```
mkdir -p ~/Projects/dial_in && cd ~/Projects/dial_in
# then start Claude Code there and paste:
Read ~/Downloads/dial-in-PLAN.md completely. It is the brief for a new Flutter app.
Copy it into this folder as CLAUDE.md. Check that the Flutter SDK, Xcode and the Android SDK
are installed (tell me what is missing) and that `gh auth status` works. Then ask me the
open questions in section 10 before you scaffold anything. Version everything on GitHub
as described in section 8.
```

---

## 1. Product in one line
A playful coffee companion that takes you from **a bag of beans** to **a dialed-in cup**: scan the beans → pick the roast → set the grinder → brew with a recipe → taste and get a fix.

- **Platforms:** Flutter. Android + iOS first, and Flutter **web** as well (some features degrade there, see §8).
- **Languages:** English + German (default; confirm).
- **App ID:** proposed `de.ueen.dialin` (confirm).

---

## 2. Navigation model — four workflows, one flow

The **home screen is a 2×2 grid** of big, tactile tiles. Each tile is a workflow you can **jump into at any time**:

| Tile | Workflow | Main output |
|---|---|---|
| 1. **Beans** | Photo of the bag label → details → roast level | A `Bean` |
| 2. **Grind** | Choose grinder → turn the dial → save setting for these beans | A `GrindSetting` per bean × grinder × method |
| 3. **Brew** | Espresso (in/ratio/out) or filter (pulse guide + timer) | A `Brew` (recipe + actual values) |
| 4. **Taste & Fix** | Tap what the cup tastes like → next action + new grind suggestion | A `TasteNote` + suggested change |

They also **flow into each other**: each workflow ends with a big "Next →" button that hands its result to the next one (Beans → Grind → Brew → Taste → back to Grind/Brew with the suggested change applied). The whole loop is a **session** ("dialing in these beans"). The home grid shows the current session, for example "Ethiopia Guji · Comandante 2.1 · 16→32 g".

Entering a workflow directly picks a sensible context (last used bean/grinder/recipe) that can be changed in the screen header.

---

## 3. Visual style

**Material 3 as the base** (navigation, accessibility, motion, theming), **skinned with playful skeuomorphism**: depth and realism like early iOS (bevels, glossy highlights, inner shadows, textures such as brushed metal for the grinder), but **comic and exaggerated**, not photo-real. Think chunky toy-like controls with thick outlines.

Use the existing **espresso cheat sheet** (the owner's Claude Design artifact "Espresso Taste Fix Cheat Sheet") as the brand base:
- Background cream `#fff8ec`, ink `#1d1a17`, accent yellow `#ffd25e`, lime `#c8e35a`, orange `#ff7a1a`, coffee browns `#d6a56a` / `#8a5a36` / `#8c5524` / `#4a2c20`, bitter green-grey `#5d6b56`.
- Type: **Bricolage Grotesque** (display, 800) + **Inter** (body), via `google_fonts` or bundled.
- Shapes: 14 px radius cards, **2 px ink outlines, hard offset shadows (3–4 px, no blur)**, pills that are slightly rotated, emoji-free custom icons.
- Add the skeuomorphic layer on top: gradients and specular highlights on the dials, knurled grinder rim, beans with a glossy sheen, a slight "squish" on press (scale + shadow shrink), and **haptics on every detent**.

Make a `ThemeExtension` with the tokens above, plus a small widget kit (`ChunkyCard`, `ChunkyButton`, `PillToggle`, `Dial`). Dark mode: a warm espresso-dark variant (later phase).

---

## 4. Workflow 1 — Beans

1. **Take a photo** of the label (camera, or pick from gallery) → it is stored as the bean's image.
2. **Read the label** (OCR) and pre-fill: roaster, name/origin, process, roast date, tasting notes. The user can always edit. Default: **on-device OCR** (`google_mlkit_text_recognition`, Android/iOS) with simple rule-based parsing (dates, "washed/natural/honey", known origins). On web, use manual entry. See §10 for the AI option.
3. **Pick the roast level** on a **colour spectrum**, extremely light → extremely dark. Use 7 stops (each stop shows a glossy bean in that colour):
   `Extremely light · Light · Medium-light · Medium · Medium-dark · Dark · Extremely dark`
   (Colours go from pale cinnamon to near black. Map them to the cheat sheet's Light/Medium/Dark bands for the recipe defaults.)
4. Show **bean age** from the roast date, using the bands on the cheat sheet: < 7 days degassing · 7–42 days ideal · 6 wk+ fading (light roasts peak later).
5. "Next → Grind".

---

## 5. Workflow 2 — Grind

### 5.1 Grinder model (set up once per grinder, through a dialog)
Grinders label their settings as **big numbers** (e.g. 0–9) with **sub-steps** in between. Settings are written `major.minor`, e.g. `2.2`, `3.1`, `−5.3`. A grinder may allow **negative** values and **several full turns** in both directions.

```
Grinder {
  id, name, type: hand | electric, photo?/style (dial colour),
  majorMin: int,            // e.g. 0
  majorMax: int,            // e.g. 9   (numbers printed on one turn of the dial)
  subSteps: int,            // marks between two numbers (e.g. 3) → see §10 Q on notation
  allowNegative: bool,
  maxTurns: int,            // how many full turns are possible (each way, if negative is allowed)
  espressoHint?, filterHint?  // optional calibration points ("espresso is around 1.2")
}
```
**Internal representation:** one **signed integer of clicks from zero** (`clicks`). Everything else (major, minor, turn) is derived for display. This makes maths, suggestions and "± n clicks" trivial and avoids float rounding errors. Write unit tests for the conversion in both directions, including negative values and turn boundaries.

The setup dialog shows a live preview of the dial while the numbers are entered, plus presets for common grinders (just ranges and steps, no brand logos).

### 5.2 Grinder screen
- The selected grinder is drawn as a **big rotatable wheel** (`CustomPainter`): numbers around the rim, sub-step ticks, a fixed pointer, knurled rim, glossy cap. Drag or fling to rotate, with **snapping to each click**, a haptic tick per click, an optional click sound, and a turn counter for multi-turn grinders.
- A big readout of the current setting (`−5.3`, plus the turn if needed, e.g. `2.1 · turn 2`).
- **Suggested setting** shown as a ghost marker on the wheel, from (in order): the last saved setting for this bean × grinder × method → the grinder's espresso/filter hint, adjusted for roast level (lighter = finer by a few clicks, darker = coarser) → the middle of the range for the method, if there is no hint at all. Always shown as a suggestion, never applied silently.
- A grinder switcher (chips/carousel) and "＋ Add grinder".
- "Save for these beans" → stores `GrindSetting{beanId, grinderId, method, clicks, date}`, keeping a history.
- "Next → Brew".

---

## 6. Workflow 3 — Brew

The user selects **Espresso** or **Filter** here (this choice also drives Taste & Fix).

### 6.1 Espresso: In · Ratio · Out
Three big values: **In (g)**, **Ratio (1:x)**, **Out (g)**, with a **chain-link toggle** between In↔Ratio and Ratio↔Out. Exactly one link is active.

- **In↔Ratio linked (default) — "keep the ratio":** edit In → Out = In × Ratio. Edit Out → In = Out ÷ Ratio. Edit Ratio → Out updates.
- **Ratio↔Out linked — "keep the dose":** In stays fixed. Edit Out → Ratio = Out ÷ In. Edit Ratio → Out updates. Edit In → Out updates (keeping the ratio).
- Defaults: **16 g in, ratio 2.0 → 32 g out**. The defaults depend on roast band (from the cheat sheet): Light 1:2.2–3 @ 94–96 °C, Medium 1:2 @ 92–94 °C, Dark 1:1.5–2 @ 90–92 °C. Target time 25–35 s, shown as a guide only ("taste decides").
- Presets: ristretto 1:1–1.5, normale 1:2, lungo 1:3–4.
- Input: steppers with long-press acceleration, plus tap to type. 0.1 g resolution for In and Out, 0.1 for ratio.
- An optional shot timer, with actual yield/time recorded into the `Brew`.

> The chain rules above are the engineer's reading of the brief. **Confirm with the owner (§10).**

### 6.2 Filter: pulse brew guide
Inspired by apps like Timer.Coffee (step-by-step timer with chimes, recipe sharing, saved grind per bag). **Don't copy their UI.** Our own simple way to show it:
- A recipe is a **list of pours**: `Pour{atSeconds, targetCumulativeGrams, label (Bloom/Pulse n), note?}` plus `dose`, `ratio`, `water temp`, `grind`, `method` (V60, Kalita, Chemex, AeroPress, Origami, Switch, …).
- **Visual:** one horizontal **staircase chart**, with cumulative water on the y axis and time on the x axis. Each pour is a step, and a playhead moves along it during the brew. Below it is one **big current-step card**: "Pulse 2 — pour to **150 g** by **0:45**", a countdown ring, and a preview of the next step. Chime + haptic at each step. The screen stays awake during the brew. The timer has to stay correct when the app is backgrounded (compute from the start timestamp, don't count ticks).
- **Quick builder:** dose + ratio + "bloom ×2–3 for 45 s" + "N equal pulses every M s" → generates the pours, and each one can then be edited.
- **Sharing:** a recipe serializes to compact JSON → base64url in a link (`https://<host>/r#<payload>` or `dialin://r/<payload>`) + **QR code** + a plain-text version that is readable in any messenger. Import from a link, QR or pasted text. No backend needed for this.

---

## 7. Workflow 4 — Taste & Fix

Based on the owner's cheat sheet ("taste it, then fix it"). The **same 3×3 grid** is used as the main input:

- Columns = **extraction**: SOUR (under) · BALANCED · BITTER (over)
- Rows = **body / concentration**: THICK · SILKY · WATERY (= "too strong" … "too weak")

| | Sour | Balanced | Bitter |
|---|---|---|---|
| **Thick** | Sour but syrupy → **Longer yield +4–6 g** | Nice, but too intense → **Longer yield +2–4 g** | Bitter, heavy, harsh → **Grind coarser** |
| **Silky** | Sharp, tangy → **Grind finer** | Sweet, round, long finish → **Sweet spot ✓** | Bitter, drying finish → **Grind coarser** |
| **Watery** | Sour and thin → **Grind finer** | Nice, but too watery → **Shorter yield −2–4 g** | Bitter but hollow → **Shorter yield −4–6 g** |

Plus:
- A **"Sour and bitter at once?"** chip → channeling: fix puck prep (break up clumps, level, tamp flat), **don't touch the grind**.
- Help for telling them apart (from the sheet): sour comes first at the tip and sides, sharp, and is gone within 5 s. Bitter builds late at the back, is dry and ashy, and is still there after 5 s.
- The rule **"One change per shot, small steps."**

**Output:** a big result card with the one thing to do, and a concrete suggestion:
- Grind change → the **new grinder setting** in the grinder's own notation (e.g. `2.2 → 2.1`). The step size is per grinder, default 1 click for espresso, editable ("my grinder needs 2 clicks to notice").
- Yield change → the new Out value (the ratio updates).
- Buttons: "Apply & go to Grind" / "Apply & brew again". Each round is logged, so the session shows the history ("Shot 1 sour/thin → finer → Shot 2 sweet spot ✓").

**Filter** variant (same grid idea, different actions): sour/weak → finer / hotter / longer contact. Bitter/harsh → coarser / cooler / shorter. Too strong → higher ratio (more water). Too weak → lower ratio. Claude Code should write a matching table, then **show it to the owner for review** before implementing it.

---

## 8. Architecture (engineer's defaults)

**Owner's rules: don't reinvent wheels, use modern best practices, build the architecture to scale and keep improving.**
Use well-maintained pub.dev packages (check publisher, popularity, recent releases and platform support) before writing custom code.
Custom code is reserved for what makes the product unique (the grinder dial, the brew staircase, the taste rules). Follow Flutter's
official **app architecture guide** (UI layer with views + view models, data layer with repositories + services). Organise the code
**feature-first**, with a pure-Dart domain layer that has no Flutter imports, so features (cloud sync, accounts, more brew methods,
community recipes) can be added later without rewrites. Repositories sit behind interfaces, so a remote sync layer can be added
next to Drift later.

- **GitHub:** create a **private** repo `dial-in` (`gh repo create --private --source . --push`) after the scaffold. `main` is protected,
  one PR per phase, Conventional Commits. **GitHub Actions:** `flutter analyze`, `dart format --set-exit-if-changed`, `flutter test`
  (incl. goldens), build web + Android (and iOS on a macOS runner when signing is set up). Dependabot for pub + Actions. Tags `vX.Y.Z`.
- **Docs:** README, `docs/ARCHITECTURE.md`, ADRs in `docs/adr/`.
- **Flutter (stable), Dart 3**, null-safe, with strict lints (`very_good_analysis` or `flutter_lints` + strict mode). Use `freezed`/`json_serializable` for models.
- **Flavors:** dev / prod from the start (`flutter_flavorizr` or `--dart-define`), with error reporting optional and off until the owner decides.
- **State:** Riverpod (with codegen). **Routing:** go_router (deep links for shared recipes).
- **Storage:** **Drift (SQLite)** for beans, grinders, settings, recipes, brews and sessions. Works on Android/iOS and on web via WASM. Images go in the app documents dir (on web: stored as blobs in IndexedDB, or skipped).
- **Domain layer** in pure Dart (grind clicks maths, ratio linking, pour generator, taste → action rules) with **thorough unit tests**. UI is thin.
- **Packages (expected):** camera/image_picker, google_mlkit_text_recognition (mobile only, behind an interface), wakelock_plus, flutter haptics/`HapticFeedback`, audioplayers or just_audio (chimes, clicks), qr_flutter + mobile_scanner, share_plus, google_fonts, intl/flutter_localizations.
- **Web:** OCR off (manual entry), camera = file picker, haptics no-op, everything else the same.
- **Offline-first, no account, no backend** in v1.
- **Folder layout:** `lib/{app, core/theme, core/widgets, features/{beans,grind,brew,taste,home}, domain, data}`.
- **CI-ready:** `flutter analyze`, `flutter test`, golden tests for the Dial and the cards.

---

## 9. Phases

1. **Scaffold & design system:** project, theme tokens, widget kit, home 2×2 grid, routing, localisation EN/DE. → Show the owner the look on web/emulator. **Get the style approved before going further.**
2. **Grind:** grinder model + setup dialog + **the wheel** (the signature screen), with persistence. Unit tests for click notation.
3. **Beans:** photo, OCR, edit form, roast spectrum, bean age.
4. **Brew – espresso:** In/Ratio/Out with chain links, roast-based defaults, shot timer, saving a brew.
5. **Taste & Fix:** espresso grid → suggestion → apply → loop, plus session history.
6. **Brew – filter:** pour model, quick builder, staircase + timer, chimes, share/import (link, QR, text). Filter taste grid (after owner review).
7. **Polish:** dark mode, animations, accessibility (TalkBack/VoiceOver labels on the dial, large text), app icon, store listing drafts, privacy policy draft (camera use, everything local).

---

## 10. Open questions — ask the owner before Phase 1 (recommended option first)

1. **Grinder notation:** with "3 sub-steps", is it (a) **3 marks between two numbers → positions .0 .1 .2 .3** (which allows the "−5.3" from the brief), or (b) 3 positions → .0 .1 .2? And how should **multiple turns** be written: `2.1 · turn 2`, `12.1` (continuous), or `+1 / 2.1`?
2. **Ratio chain rules:** confirm the behaviour in §6.1, especially what happens when In is edited while Ratio↔Out is linked.
3. **Label reading:** on-device OCR + manual edit (recommended: free, private, offline), or **AI vision** parsing for much better field extraction (needs an API key or a small backend, with cost per scan and a privacy note).
4. **App ID & name:** `de.ueen.dialin`, display name "Dial In"? English + German at launch?
5. **Web:** a full PWA at launch, or only a shareable recipe viewer/importer on web for v1?
6. **Style check:** approve the cheat-sheet palette + fonts as the brand, or explore a separate look first?

---

## 11. Owner decisions (2026-11-27) — these override the sections above

1. **Grinder notation:** set up per grinder in the "add grinder" dialog: a range of big numbers + the number of
   sub-steps (marks) between two numbers, written `major.minor` (e.g. `5.2`). `subSteps` = marks between two
   numbers → positions `.0 … .subSteps` (so 3 sub-steps → `2.0 2.1 2.2 2.3 3.0`, which allows `−5.3`). The dialog's
   live preview shows the resulting positions so the owner can check each grinder. Internally it stays signed `clicks`.
   **Multi-turn display:** `2.1 · turn 2`.
2. **Ratio chain (replaces the rules in §6.1):** the **unlinked value is always the one that is calculated**, and the
   ratio only changes when it is edited directly.
   - In↔Ratio linked (default, "keep dose"): edit In → Out = In × R · edit Ratio → Out = In × R · edit Out → In = Out ÷ R
   - Ratio↔Out linked ("keep yield"): edit Out → In = Out ÷ R · edit Ratio → In = Out ÷ R · edit In → Out = In × R
3. **Beans (replaces OCR in §4 and §8):** **no OCR / no AI in v1.** Take or pick a photo, let the user **crop/resize a
   square**, give the bean an internal ID and an **optional manually entered title**. Keep it simple. The roast-level
   spectrum stays (it drives the brew defaults); the roast date / bean age is an optional field. Drop `google_mlkit_text_recognition`.
4. **App ID / name / languages:** `de.ueen.dialin`, display name "Dial In", **German (default) + English** at launch.
5. **Web:** **full PWA** in v1 (Drift WASM, images in IndexedDB, haptics as no-ops).
6. **Style:** cheat-sheet palette + fonts are the **base, but explore further**: Material look with **early-iOS-style
   3D realism** mixed in, in a **comic** style. Phase 1 includes a style exploration (widget gallery screen) for owner review.
7. Still pending: the **filter** taste-fix table (§7) needs owner review before Phase 6.

## 12. Owner decisions, round 2 (2026-11-27): these override §11 where they differ

1. **Style:** **Satin** surface depth ("flat with a little gloss") is the default. Flat, glossy and rich stay in the style lab.
2. **Sub-steps (replaces §11.1):** "sub-steps" = clicks from one number to the next, so **3 → `9.0 · 9.1 · 9.2`**, then the
   next number. The add-grinder dialog shows a **horizontal ruler** (first number ↔ last number, with every sub-step and
   the wrap to the next turn) so the user can see what the notation means.
3. **Negative settings** read like the physical dial, with a minus in front: one click below 0 is `−9.2`. After a full
   turn below 0 is completed, the turn count goes in brackets: `−(1) 9.2`. Positive multi-turn stays `2.1 · turn 2`.
4. **Workflows are independent.** Each workflow has a **bean selector at the top**, so the bean can be switched inside
   the workflow. Beans, Brew and Taste & Fix also work **without a bean**.
   **Exception: Grind requires a bean.** If no bean exists, Grind sends the user to the Beans screen. Until Phase 3, a
   **mock bean** is seeded so Grind is usable.

## 13. Owner decisions, round 3 (2026-11-27): these override §5.1, §11 and §12 where they differ

1. **Grinder setup is a bottom sheet** with only: the name, the first and last big number (steppers left and
   right of the ruler) and the clicks between two numbers (stepper below the ruler). Type, cap colour,
   negative switch, turn count, presets and espresso/filter hints are gone. **Every dial goes below 0**
   (5 turns each way internally).
2. **Suggestions are learned in practice:** the last setting saved for this bean × grinder × method, else the
   median of other beans' settings on that grinder × method, shifted for roast. No suggestion until something
   was saved.
3. **Turn notation `(turns) big.sub`:** the number in brackets is the completed turns, in either direction:
   `2.1` → `(1) 2.1` after one full turn up, `−9.2` → `−(1) 9.2` after one full turn below 0.
4. **Bean selector:** Home has the bean selector on top. The Beans screen has none: the screen *is* the
   selector, and tapping a bean picks it and opens Brew (or returns to Grind if Grind sent you there).
5. **Depth:** satin stays for buttons, cards and the dial; symbols (comic icons) and beans are drawn flat.

## 14. Owner decisions, round 4 (2026-11-27)

1. **Finer direction** is part of the grinder sheet: "Finer towards lower / higher numbers" (default lower).
   It drives the Finer/Coarser labels on the − / + buttons and the roast shift in suggestions.
2. **The grinder setup stays editable** after saving (tune button next to the grinder chip, and in its
   menu). Changing the numbers keeps saved settings at the same reading (`2.1` stays `2.1`).
3. **Shotgun plot:** saved settings are dots on the wheel, espresso (roast brown, inner band) and filter
   (lime, outer band), with a translucent arc over each range. The legend under the dial gives the range
   in the grinder's notation. The suggestion is a hollow ring across both bands.

## 15. Owner decisions, round 5 (2026-11-28)

1. **Ruler:** only the first → last big number with the sub-step ticks (no negatives, no turn wrap), plus an
   orange "Finer" arrow. Full numbers are round everywhere: `9`, never `9.0`.
2. **Grind screen** has only the bean and grinder selectors (plus edit). **Espresso / filter is picked in Brew**;
   Grind saves for the method chosen there.
3. **Colours:** filter is water blue `#7CC6E8`. Sour lime and bitter green-grey are **taste colours**, reserved for
   Taste & Fix; selected states and primary buttons use yellow, secondary is latte.

## 16. Owner decisions, round 6 (2026-12-03)

1. **Bean editor** is a compact bottom sheet (about half the screen). The photo square shows a big "+" when it is
   empty, which signals that the photo is optional and how to add one.
2. **Grinder sheet:** under the ruler's Finer arrow, a button with the opposite arrow flips the finer direction.
   **Grinder setting** gets **continuous (default) or stepped**. Continuous positions are stored at **10 sub-ticks
   per click** and shown down to the click, with a trailing dot when the position is between clicks: `2.1·`.
   Stepped grinders snap to clicks.
3. **Grind screen:** the grinder selector looks like the bean selector, with a settings button on each grinder row.
   The suggestion box and the range legend go. One line under the wheel gives the suggestion, and the ranges stay on
   the wheel. There are no −/+ buttons: the grind is set only by turning the wheel, with **Save** and **Reset**
   buttons. The wheel shows which way to turn for finer.
4. **Shotgun plot:** espresso dots are coloured by the bean's roast level, and **only good grinds count**.
   A grind is good after **Finish** in Brew or **Sweet spot ✓** in Taste & Fix. Tries stay in the history.
5. **Brew process** (one session): grind → brew → taste is persisted. Brew shows a small grind wheel on top that
   opens Grind as a bottom sheet. After a brew: **Finish** (home, marks the grind good) or **Fix taste**. Taste &
   Fix shows the previous brew process in a selector-like container at the top, with an icon button to clear it.
6. **Grind guess:** Brew estimates a grind for a new dose/ratio from a good shot (see docs/adr/0009).
7. **Taste & Fix:** the filter table is approved as proposed (Sour/Balanced/Bitter × Strong/Medium/Weak; grind for
   extraction, ratio ±0.5/±1 for strength, temperature as a tip, channeling tips for sour + bitter).
   **No recipe editing in Taste & Fix**: yield and ratio advice is text, and the only computed value is the
   suggested grind setting. The sour/bitter help is a **tip card only**.

## 17. Owner decisions, round 7 (2026-12-08)

1. **Grind screen:** the suggestion line stays as it is; the note for next time shows only in Brew.
   There are no Save or Reset buttons: **a tap on the dial's cap goes back to the last setting**, and the
   history is a round button next to the suggestion. **Brew saves the grind**: Finish marks it good,
   Fix taste logs it as a try.
2. **Grinder name is required** (no default name). The finer arrow on the wheel goes back to the earlier direction.
3. **Filter guide:** while brewing, one **Finish / abort** button; the first tap turns it into **Sure?**, and the
   second tap ends the brew. Finish and Fix taste show only when the brew is done.
4. **Recipe actions are short:** swirl and stir take about 5 s, release 3 s, press 30 s, then the guide shows a wait
   until the next step.
5. **English only for now:** recipes are not translated; the German strings stay in `app_de.arb` for later.
6. **Wording:** yield fine-tunes body.

## 18. Owner decisions, round 8 (2026-12-08)

1. **Home:** the style-lab palette button is gone (the `/styles` route stays for development).
2. **Brew header:** the full-width bean selector is back. Espresso / filter are **tabs** that read as titles,
   with the grind as a small **bubble** (mini wheel + reading + grinder) to their right; it opens Grind as a sheet.
3. **Presets:** ristretto · lungo · turbo in one line. Tapping the picked one again **reverts to normal** (the roast
   band's default ratio); there is no separate normale pill.
4. **Less text:** no explanations for the ratio links or the timer edit; the controls speak for themselves.
5. **Brew history:** "Last brews" (the last 5 for this bean × method, good ones starred) closes the Brew screen.
6. **Taste & Fix:** the sour + bitter (channeling) pill has a **dashed outline**, like the cheat sheet. Yield advice
   leaves a **ratio note** for Brew ("Longer yield: 40 g → 45 g · 1:2.5 → 1:2.8"); the recipe itself is not changed.
   Notes also work **without a bean** (one note per method).

## 19. Owner decisions, round 9 (2026-12-08)

1. **Finer arrow** on the dial's cap and its label lean a little towards the arrowhead, so the direction reads at a glance.
2. **The cap clicks in 3D:** pressed, it sinks into its shadow with an inner shadow and a medium haptic.
3. **Cap tap:** back to the setting the panel opened with; if the wheel has not moved, the newest other saved setting
   (this bean first, then the grinder × method history). Nothing saved → nothing happens.
4. **Grinder selector** on Grind is a bit bigger (larger swatch and title).

## 20. Owner decisions, round 10 (2026-12-08)

1. **Brew is lighter:** "Last brews" moves behind a round history button in the app bar and opens as a bottom sheet
   (like Grind). Espresso / filter are **title tabs** without a container: the picked one is ink with a slanted
   yellow marker under it (also in Taste & Fix).
2. **Set** is a round yellow button like the history button (Grind's suggestion and Brew's guess line).
3. **Grind bubble** in Brew is tighter and uses a simple **mini wheel** symbol (rim ticks, cap, orange pointer).
4. **Taste & Fix** drops the "One change per shot" tagline.
5. **Grinder selector** on Grind is highlighted yellow and sized like the brew selector in Taste & Fix, with the
   scale as its detail line.
6. **Home's bean selector** shows only the bean (and its roast), no grinder or method.

## 21. Owner decisions, rounds 11–12 (2026-12-09/10)

1. **Filter recipes** are only: name, brew method (or a custom one), coffee & water, temperature, a preparation
   step, and steps with a description and a duration. The library is Timer.Coffee's 43 recipes (GPL-3.0); the
   most used five list first, the rest in groups per brew method. Sharing reads and writes Timer.Coffee's JSON
   shape, so recipes travel both ways; import lives in the new-recipe sheet. Coffee moves in 1 g, water in 10 g,
   with an optional coffee↔water link (off by default). Picking a recipe shows coffee/water and the preparation;
   Brew starts the full-screen guide right away.
2. **Espresso values** are big spinners (brown arrows on phones, +/− above and below on the web, tap to type);
   "In (g)" / "Out (g)" carry the unit.
3. **Ratio chain (replaces §11.2):** the value outside the link is the free one: editing it moves the ratio;
   editing a linked value calculates the free one. Past the ratio limits, the edited value wins.
   Default ratios: medium and no bean 1:2.0, light 1:2.5, dark 1:1.8.
4. **Taste & Fix:** "Channeling" title; cheat-sheet wording ("**extraction** … body after yield", bold);
   the sour/bitter tip names the tongue tip/sides vs the back of the mouth; the tasted brew is session-only;
   the grind fixer step is signed like the scale (finer on a lower-is-finer grinder is −n clicks); the note is
   saved only by its save button or when edited, never by default; no "saved" toasts.
5. **Grind:** a tap on the suggestion spins the wheel there; reset and spin animate fast with ease-out.
   Brew remembers grinder and setting per bean × method (from the latest brew).
6. **Brew:** the grind guess sits below In · Ratio · Out and animates in/out. The yellow history button opens
   the brew history: rows reload recipe and grind into the current bean; an "All beans" toggle (remembered)
   shows every bean, and without a bean the history always shows all. Taste rounds live under their brew.
7. **Beans:** a "Without beans" tile picks no bean; the photo crop is respected on the cover.

# Dialyn Brew — current brief

Claude Code is the lead engineer; the user is the product owner. Use your own judgment on details, ask
(AskUserQuestion, recommended option first) only on real product choices. Phases 1–6 are done; Phase 7
(polish) is in progress. The original plan and every owner round are archived in `docs/brief.md` (read it
only when you need the history behind a rule); design decisions are in `docs/adr/`.

## Product
A playful coffee companion: beans → grind → brew → taste & fix. Flutter: Android, iOS and a full PWA
(Drift WASM, images in IndexedDB, haptics no-op). App ID `de.ueen.dialin` (kept), name "Dialyn Brew" (reads as dial-in and daily brew; README wordmark from `tool/wordmark`: hopping, leaning letters; the first i is dotted with the grinder dial, the y is an ink dotless j over a yellow u, its dot a coffee drop falling from the filter dripper, so the ink reads "Dialin" and the whole "Dialyn"; "Brew" right-aligned on a yellow marker stroke; the dark variant sits on a cream card). **English only
for now** (German strings stay in `app_de.arb`). Offline-first, no account, no backend.

**Home:** 2×2 tiles (Beans · Grind · Brew · Taste & Fix) under a fixed-height bean selector (bean + roast
only). Workflows are independent; Beans, Brew and Taste work without a bean, Grind needs one (sends you to
Beans).

## Style
Cheat-sheet palette: cream `#fff8ec`, ink `#1d1a17`, yellow `#ffd25e` (selected states, primary buttons),
latte (secondary), orange `#ff7a1a`, browns `#d6a56a #8a5a36 #8c5524 #4a2c20`, filter amber `#F5A623`
(recipe card head, grind arc and dots, dripper; between the grinder yellow and the marker orange), water blue `#7CC6E8` only for
water itself (the guide's pour, Drained, a fast drawdown).
Sour lime `#c8e35a` and bitter grey-green `#5d6b56` are **taste colours, only in Taste & Fix**. Bricolage
Grotesque 800 + Inter. **C4 hand-inked** (ADR 0014): flat fills with one hard shade, 14 px cards, 2.5 px ink
outlines with a light wobble (as calm as the logo: two long waves, shadow follows the face), wobbly 4 px shadows, slightly soft, that never cover the card's line; a white swash down the top-left corner instead of gloss, sparse and small (none under 48 px, smaller on selectors and taste cells, blurred on the dial's rim, clear of the range arcs); text and numbers stay crisp.
Symbols: bean, dial, round cup, dripper (filter: amber cone, coffee bed, a drop; recipe rows and the history chip), taste grid. Home tiles: colour top (symbol with a hard drop shadow on a darker ground ellipse) + cream label band with one live line (bean age, last setting, last brew, last fix); Brew orange (plain cup filled to the brim: no front rim, saucer, steam or shadow), Taste & Fix plain sour lime. Grinder caps are yellow. App icon and home mark: the dial-cup logo (the canvas's C4 as drawn, saucer and tilt included, coffee almost to the brim, C2's squiggly heat curl; `DialCupLogo`, `tool/app_icon`), a drawing separate from the Brew cup; home shows the same logo tile.
Selectors carry no title ("Beans", "Grinder"): the symbol says it. Settings: Home's gear symbol on a yellow disc; vibration and grind guess (on by default) switches. Pickers mark the picked row by its fill only (no check mark); a bean without a photo shows as a bean in its roast colour. Comic, not photo-real. Round yellow icon buttons for actions like
Set and history. Less text: controls speak for themselves.

## Beans
Grid of beans plus a "Without beans" tile; tapping one picks it and opens Brew (or returns to Grind). Editor is
a half-height bottom sheet: optional square-cropped photo ("+" when empty), optional title, 7-stop roast
spectrum (drives brew defaults: light/medium/dark bands), optional roast date → age bands, shown as the roast's
freshness range (resting · ideal · fading, orange marker at the age; slim, no text in the editor). Freshness
colours from the cheat sheet: degassing pale lime `#f0f7cf` (the one sour tint outside Taste & Fix), ideal roast
brown `#8c5524` with cream text, fading pale grey `#e6e2db`. Card (compact, like the selector; ≤ 200 px
wide, more columns on wide screens): square photo with one row on its bottom edge, the age chip (days only, its colour the
band; opens the range as a sheet), then bag toggle and edit button (pen on the right), 34 px (full bag of oval beans /
empty bag with a floor line); under the photo the name and the roast behind its ink-ringed colour dot. An empty bag greys the card out, no "Empty" text.

## Grind
- **Grinder sheet:** required name, first/last big number (steppers beside a ruler with sub-step ticks and an
  orange Finer arrow; flip button below), clicks between numbers, continuous (default) or stepped. Editable
  after saving; readings stay the same. Every dial goes 5 turns below 0.
- **Model:** signed ticks (`GrinderScale.ticksPerClick = 4`; continuous positions between clicks show a
  trailing dot `2.1·`). Notation `big.sub`, whole numbers round (`9`, never `9.0`), turns as `(1) 2.1` and
  `−(1) 9.2`, one click below 0 is `−9.2`.
- **Screen:** bean + grinder selector (yellow, mini-wheel symbol, settings per row) and the wheel only. Marker at
  the front/bottom, finer arrow on the cap pointing where it goes finer, haptic per click (throttled on fast
  flings). Tap the cap (3D press) → back to the opening setting, else the newest other saved one. One suggestion
  line with a round Set button (tap spins the wheel there, fast ease-out) and a round history button.
- **Suggestions** are learned: last good setting for bean × grinder × method (sub-clicks kept on continuous dials), else the median of other beans'
  grinds that make the wheel's range (recent, no strays), shifted for roast. A Taste & Fix sweet spot **confirms** a grind (counts twice); Finish alone is good but unconfirmed, and a later grind fix of that brew takes it back (ADR 0016). **Shotgun plot** on the wheel: espresso dots by roast colour (inner band), filter amber
  (outer), only good grinds count. Range arcs: filter amber, espresso a light → dark roast gradient; only recent grinds make them (newest 10, however old, plus the last 60 days), older ones fade; from 5 good grinds, strays (roast-adjusted, beyond 3 robust SDs of the recent ones and at least a number off) fade and stay out of the arc, old strays go.

## Brew
Header (scrolls with the page, as in Taste & Fix): bean selector, then Espresso / Filter as title tabs (ink; the picked one has a wobbly yellow marker stroke behind its lower half) with a grind bubble
(mini wheel + reading) that opens Grind as a sheet. Brew remembers grinder + setting per bean × method, except a dial turned by hand stays through Espresso / Filter switches until the next brew is saved or the bean changes. Brew
saves the grind: **Finish** marks it good, **Fix taste** logs a try. Yellow history button → sheet of last brews
(good ones starred, taste rounds under their brew, one card each; rows reload recipe + grind into the current bean; bean and method
chips start on each time and can each be let go (list changes in place); no bean → all).
- **Espresso:** In (g) · Ratio · Out (g) as big spinners (tap to type), 0.5 g steps. Chain link: the value
  outside the link is free; editing it moves the ratio, editing a linked value recalculates it; past limits
  the edited value wins. Defaults: medium/no bean 1:2.0, light 1:2.5, dark 1:1.8, 16 g. Presets ristretto ·
  lungo · turbo (tap again → back to normal), plus a custom chip with the bean's own recipe (last custom shot or
  Taste & Fix's next shot). Grind guess for a new dose/ratio below the recipe, animated
  (ADR 0009; off in settings hides it). The bean's note above the optional shot timer (editable time), preloaded and animated in, never
  popping; for filter the note sits at the bottom.
- **Filter:** recipe list under a "Recipe" title, directly under the tab (5 most used first, the rest grouped per brew method). A recipe
  is name, brew method (or custom), coffee & water, temperature, preparation, steps (description + duration).
  Picking one shows the recipe card (tilted no more than the list's cards, name on up to two lines, amber head with the name and a labelled temperature (the total time sits under the staircase and on the list rows, whose line is coffee → water in time, led by the brew method unless the name says it; the temperature is not bold), tap → back to the list, the card sliding away as it came;
  COFFEE (1 g) / WATER (10 g, optional link) boxes, dashed line, preparation; coffee · water edits stay per bean × recipe, and while they differ a small round undo symbol above the chain link goes back to the recipe's amounts) and the staircase under it
  (hand-drawn, only slightly wavy; while brewing it ripples only at the pour); Brew starts the full-screen
  guide: coffee-coloured staircase + big step card, chime/vibrate/silent cue toggle, wakelock, time from the
  start timestamp, Finish/abort → "Sure?". Step card: a coffee flush fills it from the top and drains out at the
  bottom; the next step in larger type, no time. After the last step the clock runs on until **Drained** (fast /
  on time / slow, ±15 s, your sweet spot per recipe; ADR 0015); leaving then finishes the brew. Library = Timer.Coffee's Hoffmann recipes for now (GPL-3.0, `tool/seed_recipes.py`);
  sharing uses Timer.Coffee's JSON shape (link, QR, text), import in the new-recipe sheet.

## Taste & Fix
Previous brew (this session only) in a selector-like box with a clear button; tapping it (empty too) opens the history
to pick which brew to fix. 3×3 grid: Sour · Balanced · Bitter
× Thick/Silky/Watery (espresso, cheat-sheet cells) or Strong/Medium/Weak (filter, approved table); body label in
the silky band; dashed "Channeling" pill → puck prep / even bed, grind stays. Cheat-sheet wording ("**grind**
pulls extraction and body", yield fine-tunes body). The only computed value is the new grind (signed like the
scale, per-grinder step); yield/ratio advice is text plus a ratio note for Brew. The fix card sits below the grid's extraction legend and the Channeling pill, and wears its cell's tint and words ("Bitter but hollow") alone, for both methods; turbo (1:3, ≤ 20 s) runs longer before finer (ADR 0015). The legend adds dose ("also pulls **extraction** and body") as a
secondary extraction lever (deeper bed, slower flow, like a notch finer), never the fix; body cells offer it as a dashed "Or: More/Less dose" chip. The grind
bubble (right) shows only for a grind fix, beside the Or chip; a yield or dose fix brings the next shot's
In · Ratio · Out, saved for the bean as it is edited (Brew's custom chip); for filter it brings the recipe's coffee · water (with the link), remembered for the bean × that library recipe (the library recipe stays the template). The Or chip never ellipsizes. The yield arrow is slightly tilted
as on the cheat sheet. The note sits in the fix card under a divider, one compact line; it saves when edited. A round "?" button (bitter grey, sour-lime mark) at the right of the Channeling row, its own control, smoothly opens the tip card and scrolls it into view: sour at the tongue's tip and sides, gone in 5 s; bitter at the back of the mouth,
lingers.

## Engineering
- Flutter 3.41 / Dart 3.11, Riverpod 3 codegen, go_router, Drift (schema 13), freezed-free plain domain models
  in pure Dart (`lib/domain`), feature-first `lib/{app,core,features,domain,data}`, repositories behind
  interfaces, very_good_analysis, alchemist goldens. Don't reinvent wheels; custom code only for what is unique.
- Commands (always `export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8`): `flutter gen-l10n` · `dart run build_runner
  build -d` · `dart format lib test` · `dart fix --apply --code=<lint> <one dir>` · `flutter analyze` ·
  `flutter test --exclude-tags golden > $TMPDIR/t.log 2>&1` then grep `[E]` · `flutter test --tags golden
  --update-goldens test/goldens`.
- Test gotchas: lazy lists need `scrollUntilVisible(..., scrollable: find.byType(Scrollable).last)`; alchemist
  can't size a LayoutBuilder (wrap in a fixed SizedBox).
- **Keep context small:** redirect long command output to a file and grep it; read files by range.
- Git: branch per phase off `dev`, Conventional Commits, PR to `dev`, `main` protected; never merge without the
  owner's ask.

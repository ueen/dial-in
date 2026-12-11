# 14. Hand-inked surfaces (C4)

Date: 2026-12-11 · Status: accepted

## Context
Owner round on the design canvas: "C4 · flat, hand-inked" was picked as the app's look, with the simple
symbols of the satin Home mock redrawn in that style (round cup, Taste & Fix showing its grid), for the
whole app. Satin gradients read slightly iOS; the cheat sheet the app grew from is flat and drawn.

## Decision
- **New default depth `SurfaceDepth.inked`.** Flat fill, a hard ink shadow and an ink outline (2.5 px),
  both drawn along a wobbly copy of the shape (`inkWobble` in `core/widgets/ink_line.dart`), plus a short
  white swash in the top-left corner in place of gloss. The older depths stay in the style lab.
- **Wobble, not noise.** The wobble is a sum of three sine waves with whole cycles around each contour, so it
  has no seam, and it depends only on the shape size and a seed. A surface therefore looks the same on every
  frame and press; paths are cached per size (buttons repaint on every press frame).
  The wobble was toned down after the owner found the app squigglier than its launcher icon (amplitude factor
  0.55 for outlines, 1.0 for symbols, 0.7 for the dial's range arc, 1.1 for the home logo; the icon
  keeps 1.6 at its size).
- **Symbols** (`ComicIcon`): bean, dial from above, round cup (no saucer, no steam, no shadow), 3 × 3 taste grid. Each is drawn on
  a 240-unit grid in flat fills with one hard shade, wobbly ink and a swash, matching the design canvas.
  Symbols cast no shadow (owner round 2026-12-11); only cards and buttons do.
- **Home tiles** get a colour top with the symbol (no floor, no shadow) and a cream label band
  (`ChunkySurface.band`) with the title and one live line: freshness and age of the picked bean (else the
  bag count), its newest setting on the picked grinder, the newest brew, the newest fix; the hint until
  there is one. Tile colours: sand (Beans), yellow (Grind), the taste grid's sweet-spot orange (Brew), and
  for Taste & Fix a left-to-right fade from sour lime to bitter grey-green (the one gradient, an inked fill
  option `fadeTo`). A pouring stream on the Brew tile was tried and dropped (owner round); later the cup lost its saucer and steam.
- **Grinder cap:** Grind's yellow for every grinder (it used to vary by grinder id).
- **App icon:** the canvas's "C4 · Flat, hand-inked" logo without its saucer: a tilted cup whose crema is
  the dial (ticks, yellow cap, orange marker), with one curled heat line from C2. The icon keeps its tilt;
  the home header draws it upright and fills its tile (`DialCupLogo(tilted: false)`). It is its own drawing
  (`DialCupLogo`, also the home header's `AppMark`) and shares nothing with the Brew symbol. Rendered by
  `tool/app_icon/render_test.dart` and spread to Android (adaptive + themed), iOS and web by `flutter_launcher_icons`.
- **Dial:** flat grey rim and cream face, each with one hard shade that stays bottom right while the wheel
  turns, a flat cap with a swash, and wobbly ink circles. The ticks and numbers stay crisp.

## Consequences
- Paths are wobbled on the CPU once per size; dial circles and crescents are cached by radius.
- Text and data (numbers, ticks, readings) are never wobbled, so legibility stays as before.
- Goldens default to the inked look; the widget kit still renders every depth for comparison.

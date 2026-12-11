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
  The wobble was toned down twice after the owner found the app too squiggly. It now matches the C4 logo:
  two long, slow waves (110 and 46 units) per contour, amplitude factor 0.45 for outlines (under half a
  pixel on cards), 0.6 for symbols, 0.45 for the dial's ink circles, 0.5 for the logo. A card's shadow is
  its face's own wobbly shape, shifted, as on the logo tile.
- **Symbols** (`ComicIcon`): bean, dial from above, round cup (no saucer, no steam, no shadow), 3 × 3 taste grid. Each is drawn on
  a 240-unit grid in flat fills with one hard shade, wobbly ink and a swash, matching the design canvas.
  Symbols cast no shadow (owner round 2026-12-11); only cards and buttons do.
- **Home tiles** get a colour top with the symbol (no floor, no shadow) and a cream label band
  (`ChunkySurface.band`) with the title and one live line: freshness and age of the picked bean (else the
  bag count), its newest setting on the picked grinder, the newest brew, the newest fix; the hint until
  there is one. Tile colours: sand (Beans), yellow (Grind), the taste grid's sweet-spot orange (Brew), and
  for Taste & Fix sour lime (a lime → bitter fade was tried and dropped for the plain colour). A pouring
  stream on the Brew tile was tried and dropped (owner round); later the cup lost its saucer and steam, and its
  coffee rose to the brim, as on the logo.
- **Grinder cap:** Grind's yellow for every grinder (it used to vary by grinder id).
- **App icon:** the canvas's "C4 · Flat, hand-inked" logo as drawn: a tilted cup on its saucer, whose
  coffee fills it almost to the brim and whose crema is the dial (ticks, yellow cap, orange marker), with
  C2's curled heat line in place of C4's short one. Home shows the same logo, its whole tile
  (`DialCupLogo`, style `tile`); the icon uses the tile's face edge to edge (`bleed`) and, on Android, the
  art on a clear background (`art`). It shares nothing with the Brew symbol. Rendered by
  `tool/app_icon/render_test.dart` and spread to Android (adaptive + themed), iOS and web by `flutter_launcher_icons`.
- **Dial:** flat grey rim and cream face, each with one hard shade that stays bottom right while the wheel
  turns, a flat cap with a swash, and wobbly ink circles. The ticks and numbers stay crisp.

## Consequences
- Paths are wobbled on the CPU once per size; dial circles and crescents are cached by radius.
- Text and data (numbers, ticks, readings) are never wobbled, so legibility stays as before.
- Goldens default to the inked look; the widget kit still renders every depth for comparison.

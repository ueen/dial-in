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
- **Symbols** (`ComicIcon`): bean, dial from above, round cup on a saucer, 3 × 3 taste grid. Each is drawn on
  a 240-unit grid in flat fills with one hard shade, wobbly ink and a swash, matching the design canvas.
- **Home tiles** get a colour top with a darker "floor" ellipse under the symbol and a cream label band
  (`ChunkySurface.band`). Tile colours: sand (Beans), yellow (Grind), water blue (Brew), apricot (Taste).
- **Dial:** flat grey rim and cream face, each with one hard shade that stays bottom right while the wheel
  turns, a flat cap with a swash, and wobbly ink circles. The ticks and numbers stay crisp.

## Consequences
- Paths are wobbled on the CPU once per size; dial circles and crescents are cached by radius.
- Text and data (numbers, ticks, readings) are never wobbled, so legibility stays as before.
- Goldens default to the inked look; the widget kit still renders every depth for comparison.

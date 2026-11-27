# Architecture

Dial In follows Flutter's official [app architecture guide](https://docs.flutter.dev/app-architecture):
a **UI layer** (views + view models) on top of a **data layer** (repositories + services), with a
**pure-Dart domain layer** in the middle. Code is organised **feature-first**.

```
┌──────────────────────── UI layer (lib/features, lib/core) ────────────────────────┐
│  View (widget)  ──watches──▶  View model (Riverpod Notifier)                        │
└───────────────────────────────────────┬────────────────────────────────────────────┘
                                        │ calls
┌──────────────────────── Domain (lib/domain) — pure Dart ───────────────────────────┐
│  Value types + rules: grind clicks ⇄ notation, ratio chain, pour generator,         │
│  taste → action. No Flutter imports. Exhaustively unit tested.                       │
└───────────────────────────────────────┬────────────────────────────────────────────┘
                                        │ interfaces
┌──────────────────────── Data layer (lib/data) ─────────────────────────────────────┐
│  Repositories (abstract) ◀── implemented by ── Drift (SQLite / WASM on web)          │
│  Services: image store, haptics, sound, share/QR                                     │
└────────────────────────────────────────────────────────────────────────────────────┘
```

## Rules

- **Views are thin.** A view renders state and forwards intents. Any logic worth testing goes to the
  domain layer (pure functions/value types) or to a view model.
- **Domain has no Flutter imports.** It can be used from tests, a CLI or a future server without changes.
- **Repositories sit behind interfaces.** v1 has one implementation (Drift). A sync layer can be added
  later next to it without touching features.
- **Riverpod with codegen** (`@riverpod`) for everything injectable: router, settings, repositories.
  Generated `*.g.dart` files are committed so the project builds without running build_runner.
- **go_router** owns navigation. Every workflow has its own route (`/beans`, `/grind`, `/brew`,
  `/taste`), so deep links (shared filter recipes, Phase 6) work.

## Design system

`lib/core/theme` holds the tokens:
- `DialInColors`: the cheat-sheet palette;
- `DialInTokens`: a `ThemeExtension` for ink, outline width, radius, hard shadow and `SurfaceDepth`;
- `DialInTheme`: the Material 3 theme.

`lib/core/widgets` is the kit:

| Widget | What it is |
|---|---|
| `ChunkySurface` | The base: ink outline, hard offset shadow, skeuomorphic fill by depth |
| `Pressable` | Squish on press (scale + shadow travel), haptics, semantics, keyboard activation |
| `ChunkyCard`, `ChunkyButton` | Cards and buttons built from the two above |
| `PillToggle` | Slightly rotated pill chips for single choice |
| `Dial` | The grinder wheel: integer clicks, drag/fling with per-click snapping and haptics, slider semantics |
| `ComicIcon`, `BeanPainter` | Custom painted icons (no emoji) |

`SurfaceDepth` (`flat` / `glossy` / `rich`) switches the amount of skeuomorphism app-wide. It is
exposed in the style lab (`/styles`) so the owner can compare the options. Once the style is chosen,
the setting becomes a fixed default.

## Flavors

`--dart-define-from-file=config/{dev,prod}.json` → `Flavor.current`. Dev shows a banner. Error
reporting is compiled in only when `ERROR_REPORTING=true` (off until the owner decides).

## Platform differences

| | Android / iOS | Web (PWA) |
|---|---|---|
| Storage | Drift on SQLite | Drift on WASM + OPFS/IndexedDB |
| Images | app documents dir | IndexedDB blobs |
| Camera | camera / gallery | file picker |
| Haptics | yes | no-op |

## Decisions

See [docs/adr/](adr/).

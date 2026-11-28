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

## Data layer (from Phase 2)

| Piece | Where | What |
|---|---|---|
| Domain types | `lib/domain/{beans,grind,brew,session}` | Plain immutable classes (see ADR 0006) |
| Repository interfaces | `lib/data/repositories/repositories.dart` | `BeanRepository`, `GrinderRepository`, `GrindSettingRepository`, `SettingsRepository` |
| Drift implementation | `lib/data/local/` | `AppDatabase` (tables, migrations) + `Drift*Repository` |
| Providers | `lib/data/providers.dart` | `appDatabaseProvider` (overridden in `main` and tests) + one provider per repository |
| Shared selection | `lib/app/state/` | `WorkContext` (bean?, grinder?, method), persisted as JSON in `app_settings`; `selectedBean/GrinderProvider` |

**Grind settings are stored as signed clicks from zero** (ADR 0007). `GrinderScale` turns them into
the dial's notation (`2.1`, `(1) 2.1`, `−9.2`, `−(1) 9.2`) and back. `higherIsFiner` says which way
grinds finer; `finerSign` feeds the roast shift and the Finer/Coarser labels. Editing a grinder's
numbers remaps its position and every saved setting by reading (`GrinderScale.remapTo`, in one
transaction), so `2.1` stays `2.1` when the clicks per number change.

**Grind suggestions are learned, not configured.** A grinder is only a name and its dial scale.
`suggestGrind` (pure Dart) looks at the settings saved on that grinder × method: the newest one for this
bean wins; otherwise it takes the latest setting of every other bean, shifts each by the roast difference
and uses the median. With nothing saved yet there is no suggestion, and the screen says so.
The saved settings of both methods are drawn on the dial as a shotgun plot (`DialMark`: espresso in the
inner band, filter in the outer, with a range arc each), and a legend states the range as text.

**Schema migrations** live in `AppDatabase.migration`. v2 dropped the grinder's type, negative switch,
turns, cap colour and calibration hints (`TableMigration` rebuilds the table and keeps the rest).
v3 added `grinders.higher_is_finer` (default false). v4 added `beans.photo_at` and the `bean_photos`
blob table, and dropped the unused image path. It also stopped seeding a demo bean (existing installs keep it).

**Workflows are independent.** Home and every workflow except Beans have a bean bar at the top. Beans is
itself the selector: tapping a bean picks it and opens Brew. Beans, Brew and Taste work without a bean.
Grind needs one: with no beans it redirects to `/beans?need=grind`, and picking a bean there returns to
Grind. Grind only redirects when no bean is picked either, so a bean that was just saved (and whose stream
update has not arrived yet) does not bounce the user back.

**Beans (Phase 3).** `/beans` is a grid of `BeanCard`s plus "+ New bean". `/beans/new` and `/beans/:id`
open `BeanEditorScreen`, which pops the saved `Bean`, so each caller decides what comes next: Beans picks
it and opens Brew (or Grind), and the bean bar's picker selects it. A bean has an optional square photo
(ADR 0008), an optional title (else "Bean #id"), a roast level and an optional roast date. `BeanAge`
(pure Dart) turns the roast date into days and a `Freshness` band. The cheat sheet uses < 7 days resting
and 7–42 days ideal; light roasts use 10–56 days.

**Tests** use an in-memory `AppDatabase` (`test/helpers/pump_dial_in.dart`). Close it with
`tester.runAsync(db.close)` after unmounting the tree; closing it under fake async hangs.

## Design system

`lib/core/theme` holds the tokens:
- `DialInColors`: the cheat-sheet palette;
- `DialInTokens`: a `ThemeExtension` for ink, outline width, radius, hard shadow and `SurfaceDepth`
  (buttons, cards and the dial follow it; comic icons and beans are always drawn flat);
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

`SurfaceDepth` (`flat` / `satin` / `glossy` / `rich`) switches the amount of skeuomorphism app-wide.
The owner picked **satin** (flat with a little gloss) as the default; the style lab (`/styles`) still
lets you compare all four.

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

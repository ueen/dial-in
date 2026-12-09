# Dial In

A playful coffee companion: from a bag of beans to a dialed-in cup.
Scan the beans → pick the roast → set the grinder → brew with a recipe → taste and get a fix.

Flutter app for **Android, iOS and the web (PWA)**. German (default) and English.
Offline-first: no account, no backend.

## Status

| Phase | Scope | State |
|---|---|---|
| 1 | Scaffold & design system, home grid, routing, EN/DE, style lab | done (satin approved) |
| 2 | Grind: grinder model, setup dialog, the wheel | in review |
| 3 | Beans: photo + square crop, title, roast spectrum, bean age | — |
| 4 | Brew – espresso: In · Ratio · Out with chain links, shot timer | — |
| 5 | Taste & Fix: 3×3 grid → suggestion → loop | — |
| 6 | Brew – filter: pour guide, staircase timer, recipe sharing | — |
| 7 | Polish: dark mode, a11y, icon, store drafts | — |

The full brief and the owner's decisions are in [CLAUDE.md](CLAUDE.md).

## Run it

```sh
flutter pub get                 # also generates lib/l10n/gen
dart run build_runner build -d  # Riverpod codegen (outputs are committed)

# Dev flavor (shows a DEV banner)
flutter run --dart-define-from-file=config/dev.json
# Web without Chrome: serve, then open the printed URL in Safari
flutter run -d web-server --dart-define-from-file=config/dev.json
# Release
flutter build web --dart-define-from-file=config/prod.json
```

## Checks

```sh
dart format --set-exit-if-changed lib test
flutter analyze
flutter test                    # unit, widget and golden tests
flutter test --update-goldens   # after an intended visual change
```

Goldens come in two flavours (see [ADR 0005](docs/adr/0005-golden-tests-with-alchemist.md)):
`test/**/goldens/ci/` (text drawn as blocks, committed, compared on CI) and
`test/**/goldens/macos/` (real text, local only, gitignored).

## Layout

```
lib/
  app/        app widget, router, flavor config, app-wide settings
  core/       theme tokens + widget kit (ChunkyCard, ChunkyButton, PillToggle, Dial, …)
  domain/     pure Dart: no Flutter imports, fully unit tested
  data/       repositories + Drift (from Phase 2)
  features/   one folder per workflow: home, beans, grind, brew, taste, styles
  l10n/       ARB files (de, en)
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) and [docs/adr/](docs/adr/).

## Contributing

One branch and PR per phase, [Conventional Commits](https://www.conventionalcommits.org/),
releases tagged `vX.Y.Z`.

## License

Dial In is free software under the [GNU General Public License v3.0](LICENSE).

Fonts: Bricolage Grotesque and Inter, both under the SIL Open Font License (see `assets/fonts/OFL-*.txt`).

## Web

The web app is static and can be hosted anywhere. The [Pages workflow](.github/workflows/pages.yml)
publishes it to https://ueen.github.io/dial-in/ when a release is published (or by hand).

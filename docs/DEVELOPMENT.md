# Developing Dialyn Brew

Flutter 3.41 / Dart 3.11, Riverpod 3 (codegen), go_router, Drift. The brief and the owner's decisions are in
[CLAUDE.md](../CLAUDE.md), the design decisions in [adr/](adr/), the structure in [ARCHITECTURE.md](ARCHITECTURE.md).

## Run it

```sh
flutter pub get                 # also generates lib/l10n/gen
dart run build_runner build -d  # Riverpod and Drift codegen (outputs are committed)

# Dev flavor (shows a DEV banner)
flutter run --dart-define-from-file=config/dev.json
# Web without Chrome: serve, then open the printed URL in Safari
flutter run -d web-server --dart-define-from-file=config/dev.json
# Release
flutter build web --dart-define-from-file=config/prod.json
# Android: arm64 only, native libs compressed (~16 MB), Dart symbols kept apart
flutter build apk --release --obfuscate --split-debug-info=build/symbols \
  --dart-define-from-file=config/prod.json
```

Release builds are signed with the ueen upload key when a git-ignored
`android/key.properties` (`storeFile`, `storePassword`, `keyAlias`,
`keyPassword`) is present, otherwise with the debug key.

## Checks

```sh
dart format --set-exit-if-changed lib test
flutter analyze
flutter test --exclude-tags golden          # unit and widget tests
flutter test --tags golden test/goldens     # goldens
flutter test --tags golden --update-goldens test/goldens   # after an intended visual change
```

Goldens come in two flavours (see [ADR 0005](adr/0005-golden-tests-with-alchemist.md)):
`test/**/goldens/ci/` (text drawn as blocks, committed, compared on CI) and
`test/**/goldens/macos/` (real text, local only, gitignored).

## Layout

```
lib/
  app/        app widget, router, flavor config, app-wide state
  core/       theme tokens + widget kit (ChunkyCard, ChunkyButton, PillToggle, …)
  domain/     pure Dart: no Flutter imports, fully unit tested
  data/       repository interfaces + Drift implementation
  features/   one folder per workflow: home, beans, grind, brew, taste, settings
  l10n/       ARB files (en; de kept for later)
```

## Contributing

A branch and PR per phase off `dev`, [Conventional Commits](https://www.conventionalcommits.org/),
releases tagged `vX.Y.Z`. `main` is protected.

## Web

The web app is static and can be hosted anywhere. The [Pages workflow](../.github/workflows/pages.yml)
publishes it to https://ueen.github.io/dial-in/ when a release is published (or by hand).

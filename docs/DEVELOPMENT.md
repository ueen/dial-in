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
# Android: arm64 only, native libs compressed; the same command as the Release
# workflow and F-Droid's build, so F-Droid can reproduce it
flutter build apk --release --target-platform=android-arm64 \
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

## Releasing

1. Bump `version` in `pubspec.yaml` (the build number is F-Droid's version code) and add
   `fastlane/metadata/android/en-US/changelogs/<build number>.txt`.
2. Tag `vX.Y.Z` (no suffix: F-Droid reads the tag) and push it. The
   [Release workflow](../.github/workflows/release.yml) builds the unsigned arm64 APK.
3. Strip its debug signature, align it (`zipalign.py --page-size 16 --pad-like-apksigner`) and sign it
   with the ueen key (v2 only, `--alignment-preserved`), then attach it to the published GitHub release as
   `dialyn-brew-X.Y.Z-arm64.apk`. F-Droid rebuilds the tag, checks that its APK matches this one and
   ships it with our signature. The store text and screenshots live in `fastlane/`.

## Web

The web app is static and can be hosted anywhere. The [Pages workflow](../.github/workflows/pages.yml)
publishes it to https://ueen.github.io/dial-in/ when a release is published (or by hand).

# Wiremit Flutter Practical

A Flutter app (Android and iOS targets) with a dashboard, an add-card-to-wallet
flow and an identity verification flow with a mocked liveness check.
Everything is mocked inside the app: there is no backend.

- [DECISIONS.md](DECISIONS.md): dated log of decisions, dead ends and changes of mind
- [AI_USAGE.md](AI_USAGE.md): exactly what AI assistance was used for

## Requirements

- Flutter stable (developed on 3.50.1, Dart 3.14)
- Android SDK with command-line tools, and an Android emulator or device
- Git

Check your setup with:

```bash
flutter doctor
```

## Run the app from a fresh clone

```bash
git clone https://github.com/costa-developer/wiremit_app.git
cd wiremit_app
flutter pub get
```

Start an emulator (this project was developed on a Pixel 7 emulator):

```bash
flutter emulators
flutter emulators --launch Pixel_7
```

Wait for the Android home screen, then confirm Flutter sees it:

```bash
flutter devices
```

Run the app, using the device id from the previous command:

```bash
flutter run -d emulator-5554
```

The first Android build is slow (several minutes). Later runs are much faster.
While the app runs: `r` hot reloads, `R` hot restarts, `q` quits.

## Run the tests

The component library lives in its own package, `packages/wm_ui`, with its own tests
(WCAG contrast checks for both palettes, money formatter):

```bash
cd packages/wm_ui
flutter test
cd ../..
```

Analyse the whole project:

```bash
flutter analyze
```

`flutter analyze` currently reports info-level notes that
`package:flutter/material.dart` is deprecated. It still works on this Flutter
version, and the choice is logged in DECISIONS.md.

## Project layout

- `lib/`: the app (settings and state with Riverpod, screens)
- `packages/wm_ui/`: design tokens, themes and reusable components
- `assets/fonts/`: Poppins, bundled (no runtime font fetching)

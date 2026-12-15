# Wiremit Flutter Practical

A Flutter app (Android and iOS targets) with three parts of the Wiremit app: a
**dashboard**, a flow to **add a card to Apple Pay or Google Pay**, and a flow to
**verify identity** with a document and a liveness check. Everything is mocked
inside the app. There is no backend.

- [DECISIONS.md](DECISIONS.md): dated log of decisions, dead ends and changes of mind
- [AI_USAGE.md](AI_USAGE.md): exactly what AI assistance was used for
- Screenshots: [docs/screenshots](docs/screenshots)

## Run the app from a fresh clone

Requirements: Flutter stable (developed on 3.50.1, Dart 3.14), the Android SDK, an
emulator or a phone, and Git. Check your setup with `flutter doctor`.

    git clone https://github.com/costa-developer/wiremit_app.git
    cd wiremit_app
    flutter pub get
    flutter devices
    flutter run -d <device-id>

The first Android build is slow (several minutes). While the app runs: `r` hot
reloads, `R` hot restarts, `q` quits. Native changes (new plugins, Android
settings) need a full restart, not a hot reload.

### Run the tests

    flutter test
    cd packages/wm_ui && flutter test
    cd packages/wm_ui && flutter test --update-goldens --tags golden
    flutter analyze

`flutter analyze` reports info-level notes that `package:flutter/material.dart` is
deprecated. It still works on this Flutter version (see DECISIONS.md). CI runs the
analysis and the tests on every push and skips the golden tag, because goldens drawn
on macOS differ slightly from Linux.

### Tested on

- Samsung Galaxy A06 (SM-A065F), Android, physical device
- Android emulator, Pixel 7 profile
- TODO(Tendai): add any other device. iOS was not tested (no Xcode on this Mac).

### Debug switches

Open **Profile**, then the **Debug** section:

| Switch | Effect |
| --- | --- |
| Make the dashboard fail to load | The next load or pull to refresh fails, showing the error state with retry |
| Make the liveness check fail | The next selfie check fails on its second step, showing Liveness failed |
| Make the card not eligible for wallet | The next Add to wallet fails with the not-eligible message |

Wallet code rules: any 6-digit code is accepted except `000000`. Three wrong codes end
in the failure screen. The switches reset when the app restarts.

## Architecture and patterns

    lib/
      core/       shared logic: validators, formatters, settings, security, debug flags
      data/       repository implementations (mock), DTOs, providers
      domain/     models and interfaces (repositories, wallet service)
      features/   one folder per feature: dashboard, card, wallet, identity,
                  activity, settings, gallery, shell
    packages/wm_ui/   design tokens, themes and all reusable components

- **Repository pattern.** Screens and providers depend on `DashboardRepository`. The
  mock reads bundled JSON after a 900 ms delay. A real API client would implement the
  same interface, and `providers.dart` is the single place that picks the
  implementation.
- **DTO to domain mapping.** DTOs mirror the JSON (snake_case, strings). They convert to
  domain models with typed enums and `DateTime`. Unknown enum values throw instead of
  defaulting to something wrong.
- **State management: Riverpod.** `AsyncValue` models the loading, error and data
  states we have to design anyway, and providers are easy to override with fakes in
  tests. Automatic retries are switched off so the error state stays visible.
- **Services behind interfaces.** Device authentication, file picking, wallet
  provisioning and the encrypted image store each sit behind an interface, so screens
  and tests never touch a plugin directly.
- **State machine for liveness.** `LivenessSession` knows nothing about the camera. It
  takes elapsed time through `tick()`, so pass, timeout and fail are unit-tested with
  simulated time.
- **Tokens in one place.** Colours (`ThemeExtension`), type scale, spacing, radius,
  touch targets and motion live in `packages/wm_ui/lib/src/tokens`. Changing a value
  there changes the whole app.
- **Money as integer cents.** Avoids floating-point drift.

## Privacy note

- Captured identity images (document and selfie) are encrypted with **AES-256-GCM**
  before they are written to disk. The key is random, created on first use, and stored
  only in the platform secure storage (Android Keystore, iOS Keychain). Only
  ciphertext (nonce, ciphertext and authentication tag) is written. A unit test checks
  that the file on disk does not contain the plain bytes.
- Images are deleted when the identity flow is submitted, abandoned (the flow's
  provider is disposed) and by `deleteAll()`, which also destroys the key.
- Card details: the number is masked everywhere. **Show details** asks for biometrics
  or the device passcode, shows a made-up sample number for 30 seconds, then hides
  again. The details also hide when the app leaves the foreground, so they do not show
  in the app switcher. Card data and image bytes are never logged.
- The camera permission is requested just in time, after an explanation, with handling
  for denied, permanently denied (opens system settings) and no-camera states.

## Performance note

- Startup: TODO(Tendai): measure with `flutter run --profile` on your phone and write
  the time to first frame here.
- The 1,000 activity items are built lazily with `ListView.builder`, with stable keys
  per row.
- TODO(Tendai): one thing you observed and improved in Flutter DevTools, with a
  screenshot if you have one. If you did not get to it, say so here.

## Dependencies

| Package | What it does | Why | Cost to remove |
| --- | --- | --- | --- |
| flutter_riverpod | State management | Allowed by the brief; `AsyncValue` fits loading, error and data; easy to fake in tests | High: every provider and screen uses it |
| shared_preferences | Remembers theme mode and hide-balance | Tiny, standard key-value store | Low: two providers |
| local_auth | Biometrics or device passcode for Show details | Low-level primitive allowed by the brief | Low: one service |
| camera | Live camera preview and capture | Needed for document and selfie capture | Medium: capture steps fall back to simulation |
| permission_handler | Camera permission and opening system settings | Needed for the denied and permanently denied states | Low: one class |
| file_picker | Upload a file or choose from the gallery (JPG, PNG, PDF) | One package covers file and image picking, so image_picker is not needed | Low: one service |
| flutter_secure_storage | Holds the encryption key | Keystore and Keychain backed | Low: one class |
| cryptography | AES-GCM encryption | Well-reviewed, so no hand-rolled crypto | Low: one class |
| path_provider | App-private folder for the encrypted files | Standard way to get the support directory | Low: one function |
| wm_ui (local package) | The component library | Required by the brief | Not applicable |

No UI kits, component libraries, or identity and liveness SDKs. Poppins is bundled in
`assets/fonts` and never fetched at runtime.

## Design language

- **Tokens:** type scale, 4 pt spacing, radii (inputs 8, cards 12, pills 999), 48 px
  touch targets, and 200 ms ease-out motion that respects the system reduce-motion
  setting.
- **Palette:** a deep teal primary on soft neutral backgrounds, with separate light and
  dark values for every semantic token (primary, primary pressed, background, surface,
  text primary and secondary, border, success, warning, error). A unit test in
  `packages/wm_ui` checks every text and background pair against WCAG AA (4.5:1) in
  both themes, and all 28 pairs pass.
- **Theme mode:** follows the system, with an override in Profile that is remembered
  between launches.
- **Accessibility:** semantic labels, live regions for state changes, text scaling that
  grows rows instead of clipping, and each liveness prompt announced to screen readers.
- **Component gallery:** Profile, then Design, shows every component in each state in
  light and dark.
- **Wallet buttons** follow Apple's and Google's own wording and look (black button,
  "Add to Apple Wallet" on iOS, "Add to Google Wallet" on Android, platform system
  font). They are drawn approximations, not the official artwork.

## UX rationale

**Principles applied and where.**
- *Progressive disclosure:* card details stay hidden until the customer authenticates,
  and the identity flow shows one step per screen with a step indicator.
- *Fitts's law:* the main action is a full-width 52 px button near the thumb, and every
  tappable element keeps a 48 px target.
- *Jakob's law:* bottom navigation (Home, Cards, Activity, Profile) and a card with a
  wallet button follow the patterns people already know from other banking apps.
- *Nielsen's heuristics:* visibility of system status (resend timer, "Hides
  automatically in 0:29", liveness progress ring and chips); error prevention (the
  Verify button stays disabled until the code is complete and the terms are ticked);
  recognition over recall (the card summary stays on screen during the wallet steps).

**Trust in the wallet and identity flows.**
- The number is masked by default, and revealing it needs device authentication. It
  hides after 30 seconds and whenever the app leaves the foreground.
- The camera permission prompt comes after a short explanation, never cold.
- The consent screen says, at the moment of agreeing, that photos are encrypted on the
  phone and deleted once submitted.
- Failures say what happened, that nothing was added or sent, and what to do next.
  They never blame the customer.

**Palette.** A deep teal primary reads as calm and financial without looking like the
default blue. Both themes use the same semantic tokens, and a unit test checks every
text and background pair against WCAG AA (4.5:1). All 28 pairs pass, so contrast is
verified in code and not judged by eye.

**Apps I aspire to match.** TODO(Tendai): name two or three apps and what specifically
you admire in each, for friendliness and for performance. Be concrete (for example "how
the app shows a skeleton before the balance loads").

**One deliberate deviation from the wireframes.** TODO(Tendai): pick one you can
defend. Candidates: the swipeable card pager with dots, the tinted identity banner, the
category icons on activity rows, or the unboxed balance. Say what you changed and why.

**Where I traded form against function.**
- The wallet button ignores the brand colours, because Apple and Google require their
  own look. Recognition and trust matter more than consistency there.
- The card face keeps the same artwork in light and dark and caps its text scaling at
  120 percent. It stands for a physical card, so it should not reflow like body text.
  The same details are spoken in full to screen readers.
- The liveness prompts are shown and announced, and haptics confirm each step, so the
  check does not depend on sight alone.

## Assumptions

- The brief's sample customer is Rudo Moyo. This build shows my own name and photo for
  the demo (logged in DECISIONS.md). Replace `assets/data/dashboard.json` and the
  avatar image to revert.
- Wallet and identity status are kept in memory for the app session and reset on
  restart.
- The revealed card number and CVV are made-up sample values.
- The one-time code is described as sent by SMS to a masked number, but no SMS is sent.

## Known issues and not finished

- **Front camera on the Samsung A06:** the camera plugin fails to initialise the front
  camera on this phone (a null check inside `camera_android_camerax`). The app falls
  back to a simulated preview so the liveness flow can still be completed. The
  document step works with the camera and with file upload.
- The notification bell and the second demo card are placeholders.
- iOS was not built or tested.

## What I would do next

- Fix the front-camera initialisation (another camera package version, or the Camera2
  implementation) and test on more devices.
- Add iOS testing and a real Apple Pay and Google Pay integration behind the existing
  wallet interface, using the official button artwork.
- More widget tests for the wallet and identity flows, and goldens for more components.
- Move from `material.dart` to `material_ui` once it is stable.

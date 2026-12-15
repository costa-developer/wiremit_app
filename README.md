# Wiremit Flutter Practical

A Flutter app (Android and iOS targets) implementing three core workflows of the Wiremit app: a **dashboard**, a flow to **add a card to Apple Pay or Google Pay**, and an **identity verification flow** with document capture and a liveness check. All data and platform services are mocked locally within the app.

* [DECISIONS.md](DECISIONS.md): Dated log of architectural decisions, trade-offs, and iterations
* [AI_USAGE.md](AI_USAGE.md): Summary of AI assistance used during development
* Screenshots: [docs/screenshots](docs/screenshots)

## Run the app from a fresh clone

**Requirements:** Flutter stable (developed on 3.50.1, Dart 3.14), the Android SDK, an emulator or physical device, and Git. Verify your environment with `flutter doctor`.

```bash
git clone https://github.com/costa-developer/wiremit_app.git
cd wiremit_app
flutter pub get
flutter devices
flutter run -d <device-id>
```

The initial Android build takes several minutes. While running in debug mode, use `r` for hot reload, `R` for hot restart, and `q` to quit. Native changes (such as new plugins or Android manifest updates) require a full restart rather than a hot reload.

### Run the tests

```bash
flutter test
cd packages/wm_ui && flutter test
cd packages/wm_ui && flutter test --update-goldens --tags golden
flutter analyze
```

`flutter analyze` reports info-level deprecation notices regarding `package:flutter/material.dart`, which remains fully functional on this Flutter version (see [DECISIONS.md](DECISIONS.md)). CI runs static analysis and unit/widget tests on every push while skipping golden tests to avoid cross-platform font rendering differences between macOS and Linux.

### Tested on

* Samsung Galaxy A06 (`SM-A065F`), Android, physical device
* Android Emulator (Pixel 7 profile)
* iOS was not built or tested (no Xcode environment available on the development machine).

### Debug switches

Navigate to **Profile > Debug** in the app to simulate edge cases and failure states:

| Switch | Effect |
| --- | --- |
| **Make the dashboard fail to load** | Causes the next initial load or pull-to-refresh to fail, displaying the error state with a retry action |
| **Make the liveness check fail** | Causes the next selfie liveness check to fail on its second step, displaying the failure screen |
| **Make the card not eligible for wallet** | Causes the next "Add to wallet" attempt to fail with a not-eligible message |

**Wallet verification code rules:** Any 6-digit code is accepted except `000000`. Entering three invalid codes routes to the failure screen. Debug switches reset automatically when the app restarts.

## Architecture and patterns

```text
lib/
  core/           Shared logic: validators, formatters, settings, security, debug flags
  data/           Mock repository implementations, DTOs, Riverpod providers
  domain/         Domain models and repository/service interfaces
  features/       Feature modules: dashboard, card, wallet, identity,
                  activity, settings, gallery, shell
packages/wm_ui/   Design tokens, themes, and reusable UI components
```

* **Repository pattern:** Screens and providers depend on `DashboardRepository`. The mock implementation reads bundled JSON after a simulated 900 ms network delay. Swapping in a live API client only requires implementing the same interface and updating `providers.dart`.
* **DTO to domain mapping:** DTOs mirror raw JSON (`snake_case` fields and strings) and map cleanly to domain models with typed enums and `DateTime` objects. Unknown enum values throw explicitly rather than falling back silently.
* **State management (Riverpod):** `AsyncValue` models loading, error, and data states consistently across the app and makes providers straightforward to override with fakes in tests. Automatic retries are disabled so error states remain visible until the user retries.
* **Services behind interfaces:** Biometric/device authentication, file picking, wallet provisioning, and encrypted image storage sit behind abstract interfaces so screens and tests never couple directly to platform plugins.
* **State machine for liveness:** `LivenessSession` is decoupled from the camera plugin. It advances via elapsed time passed into `tick()`, enabling deterministic unit testing for pass, timeout, and failure scenarios.
* **Centralized design tokens:** Colors (`ThemeExtension`), typography scales, spacing, border radii, touch targets, and motion durations live in `packages/wm_ui/lib/src/tokens`.
* **Integer cents for currency:** Monetary values are stored and calculated as integer cents to prevent floating-point rounding drift.

## Privacy and security

* **Encrypted local storage:** Captured identity images (document and selfie) are encrypted using **AES-256-GCM** before being written to disk. A random encryption key is generated on first use and stored exclusively in platform secure storage (Android Keystore / iOS Keychain). Only ciphertext (nonce, encrypted payload, and authentication tag) touches the filesystem, verified by a unit test ensuring raw image bytes are never persisted.
* **Automatic cleanup:** Captured images are wiped immediately upon submission, when the identity flow is abandoned (provider disposal), or via `deleteAll()`, which also destroys the encryption key.
* **Masked card details:** Card numbers are masked by default. Tapping **Show details** requires biometric or device passcode authentication, reveals sample card details for 30 seconds, and automatically re-masks them—both on timer expiry and whenever the app moves to the background (preventing exposure in the app switcher). Card numbers and image bytes are never logged.
* **Just-in-time permissions:** Camera permission is requested only after an in-context explanation, with dedicated handling for denied, permanently denied (deep-linking to system settings), and missing-camera states.

## Performance note

* **Startup:** Measured in profile mode on a physical Android device (Samsung `SM-A065F`) using `flutter run --profile --trace-startup`, as debug builds run JIT-compiled and overstate startup cost. Time to first frame was **1,524 ms** (`1,524,353 µs`). Framework initialization accounted for **1,194 ms** (`1,194,459 µs`, \~78%), and the time from framework initialization to the first frame was **330 ms** (`329,894 µs`).
* **DevTools & startup optimization:** In Flutter DevTools, most of the startup duration is spent in Flutter engine and Dart VM initialization, which application code cannot reduce. Within `main()`, `SharedPreferences.getInstance()` is awaited before `runApp()` so the saved theme mode is available on the first frame—deferring it would cause a visible theme flash for a negligible time saving. To keep perceived startup fast, the dashboard renders skeleton loaders immediately while data loads.
* **List rendering:** The 1,000 activity items are rendered lazily via `ListView.builder` with stable keys per row.

## Dependencies

| Package | Purpose | Rationale | Removal Impact |
| --- | --- | --- | --- |
| `flutter_riverpod` | State management | `AsyncValue` cleanly models async UI states; easy to override in tests | High: used across all screens and providers |
| `shared_preferences` | Local key-value persistence | Lightweight storage for theme mode and balance visibility preferences | Low: isolated to two providers |
| `local_auth` | Biometric and passcode authentication | Standard platform primitive for gating sensitive card details | Low: isolated to one service |
| `camera` | Live camera preview and capture | Required for document and selfie liveness capture | Medium: capture flows fall back to simulation |
| `permission_handler` | Runtime permission checks | Handles denied and permanently denied camera permission states | Low: isolated to one class |
| `file_picker` | Document and gallery selection | Supports JPG, PNG, and PDF selection in a single package | Low: isolated to one service |
| `flutter_secure_storage` | Encryption key storage | Backed by Android Keystore and iOS Keychain | Low: isolated to one class |
| `cryptography` | AES-256-GCM encryption | Audited cryptographic implementation avoiding custom crypto | Low: isolated to one class |
| `path_provider` | App-private directory lookup | Standard way to resolve the local support directory | Low: isolated to one function |
| `wm_ui` (local) | Component library | Encapsulates design tokens, themes, and reusable widgets | Not applicable |

No third-party UI kits or external identity/liveness SDKs are used. The `Poppins` font family is bundled locally in `assets/fonts` and never fetched over the network at runtime.

## Design language

* **Tokens:** Structured type scale, 4 pt spacing grid, consistent border radii (inputs `8`, cards `12`, pills `999`), 48 px minimum touch targets, and 200 ms ease-out transitions that respect system reduce-motion preferences.
* **Palette:** A deep teal primary accent paired with soft neutral surfaces, defining distinct light and dark semantic tokens (`primary`, `primaryPressed`, `background`, `surface`, `textPrimary`, `textSecondary`, `border`, `success`, `warning`, `error`). A unit test in `packages/wm_ui` verifies all 28 foreground/background pairs against WCAG AA (4.5:1) contrast requirements in both themes.
* **Theme mode:** Defaults to the system theme, with an in-app override in **Profile** persisted across sessions.
* **Accessibility:** Semantic labels, live regions for dynamic status updates, flexible row layouts that expand cleanly with system text scaling, and screen-reader announcements for each liveness prompt.
* **Component gallery:** Accessible via **Profile > Design**, showcasing every `wm_ui` component across all states in both light and dark modes.
* **Wallet buttons:** Built in accordance with the **Apple Pay Human Interface Guidelines** and **Google Pay Brand Guidelines** (black button fill, platform-specific system typography, `"Add to Apple Wallet"` on iOS and `"Add to Google Wallet"` on Android).

## UX rationale

### Principles applied

* **Progressive disclosure:** Sensitive card details remain hidden until device authentication succeeds, and identity verification breaks a multi-step process into focused, single-task screens with clear step indicators.
* **Fitts's law:** Primary actions use full-width 52 px buttons positioned within easy thumb reach, and all interactive controls maintain at least a 48 px touch target.
* **Jakob's law:** Bottom navigation (`Home`, `Cards`, `Activity`, `Profile`) and card-centric wallet actions align with established mobile banking conventions.
* **Nielsen's heuristics:** Visibility of system status (OTP resend countdown, auto-hide timer for card details, liveness progress ring), error prevention (disabling verification until a complete 6-digit code and terms consent are provided), and recognition over recall (keeping the card summary visible throughout the wallet provisioning flow).

### Trust in wallet and identity flows

* Card details are masked by default, gated behind device authentication, auto-hidden after 30 seconds, and immediately cleared when backgrounded.
* Camera permissions are preceded by a clear explanation screen rather than a cold system prompt.
* The consent screen explicitly states at the moment of agreement that captured photos are encrypted on-device and deleted upon submission.
* Error states communicate clearly what happened, confirm that no data was transmitted or added, and offer a direct recovery action.

### Apps I aspire to match

* **Paytm:**
  * *Speed to core actions:* Paying or sending money takes very few taps from the home screen, keeping common actions (scan, pay, send) immediately within reach. Wiremit's primary actions are structured for the same immediacy.
  * *Familiar, approachable hierarchy:* Simple labels and recognizable icons make the interface approachable for first-time smartphone users as well as experienced ones. The activity list follows this pattern by assigning category icons to merchants and person icons to peer transfers so rows are scannable at a glance.
  * *Clear states under weak networks:* Pending and failed payment states are communicated clearly rather than leaving users guessing. In Wiremit, status chips appear only on pending, failed, and cancelled activity rows so attention goes directly to items that need it.
* **Nedbank:**
  * *Built-in conversational assistant:* Modern software is shifting toward service-as-a-software, where users prefer asking a direct question and getting an immediate answer rather than hunting through nested menus. Nedbank's in-app chatbot makes support and everyday tasks accessible through natural conversation alongside traditional navigation.

### Deliberate deviation from the wireframes

* **Selective status chips on activity rows:** The wireframe shows a status chip on the sample activity row. In the built list, the "Paid" status chip is omitted from completed transactions and shown only for **Pending**, **Failed**, and **Cancelled** items. Showing a "Paid" pill on almost every row added visual noise and made exceptions harder to spot. Transaction direction remains clear via the formatted amount itself (a minus sign for outgoing funds and a green plus sign for incoming funds), keeping the information where the user naturally reads it while highlighting items that require attention.

### Trade-offs between form and function

* **Platform wallet button styling:** Wallet buttons intentionally depart from the app's teal brand palette to follow Apple and Google visual guidelines, prioritizing user recognition and trust at the moment of card provisioning.
* **Fixed card face scaling:** The virtual card retains consistent dark artwork across light and dark themes and caps text scaling at 120% so it preserves the proportions of a physical card without layout clipping, while full card details remain accessible to screen readers.
* **Multimodal liveness feedback:** Liveness steps combine visual prompts, screen-reader announcements, and haptic feedback so the flow does not rely solely on visual cues.

## Assumptions

* The demo profile uses custom sample user details and avatar assets (logged in [DECISIONS.md](DECISIONS.md)); replace `assets/data/dashboard.json` and the avatar image to revert to the default sample customer (`Rudo Moyo`).
* Wallet provisioning status and identity verification state are held in memory for the active session and reset on app restart.
* Revealed card numbers, expiry dates, and CVV values are static mock data.
* The OTP step simulates SMS delivery to a masked phone number without sending an actual SMS.

## Known issues and limitations

* **Front camera initialization on Samsung Galaxy A06:** The `camera_android_camerax` plugin encounters a null-check failure when initializing the front camera on this device. The app detects this failure and falls back cleanly to a simulated camera preview so the liveness flow remains testable end-to-end. Rear camera document capture and file upload work normally.
* **Placeholder elements:** The dashboard notification bell and the secondary demo card are non-interactive placeholders.
* **iOS target:** The iOS build has not been compiled or tested on a simulator or device due to the absence of Xcode on the development machine.

## What I would do next

* **Resolve front-camera initialization on Samsung Galaxy A06:** Test alternative `camera_android` versions or switch to the Camera2 backend so the live front camera preview works natively without falling back to simulation.
* **iOS verification and official wallet SDK artwork:** Build and verify both flows on an iOS simulator/device in Xcode, and integrate official PassKit and Google Pay button assets behind the existing wallet provisioning interface.
* **Expand test coverage:** Add end-to-end widget tests for the full wallet provisioning and identity verification flows, plus golden tests across additional components in `wm_ui`.
# Wiremit Flutter Practical

A Flutter mobile application (targeting Android and iOS) implementing three core flows of the Wiremit platform: a **financial dashboard**, **card provisioning for Apple Pay and Google Pay**, and **identity verification** featuring document capture and a liveness check. All data, network latency, and third-party services are mocked locally with no external backend dependencies.

* [DECISIONS.md](DECISIONS.md): Architectural decisions, trade-offs, and implementation notes
* [docs/screenshots](docs/screenshots): UI reference and flow captures

## Getting Started

### Prerequisites

* Flutter SDK (developed and verified on Flutter 3.50.1 / Dart 3.14)
* Android SDK and an emulator or physical Android device
* Git

Verify your local environment before building:

```bash
flutter doctor
```

### Installation & Running

```bash
git clone https://github.com/costa-developer/wiremit_app.git
cd wiremit_app
flutter pub get
flutter devices
flutter run -d <device-id>
```

*Note: Initial Android builds take a few minutes to compile Gradle dependencies. During active development, press `r` for hot reload, `R` for hot restart, or `q` to quit. Changes to native configurations or plugins require a full restart.*

### Running Tests & Static Analysis

```bash
# Run core application tests
flutter test

# Run UI package unit and widget tests
cd packages/wm_ui && flutter test

# Regenerate golden files
cd packages/wm_ui && flutter test --update-goldens --tags golden

# Run static analysis
flutter analyze
```

`flutter analyze` emits info-level deprecation notices regarding `package:flutter/material.dart`, which remains fully functional on this SDK version (see `DECISIONS.md` for details). CI pipelines run static analysis and the standard test suite on every push, excluding `--tags golden` to avoid cross-platform font-rendering diffs between macOS and Linux.

### Verified Environments

* **Physical Device:** Samsung Galaxy A06 (`SM-A065F`, Android)
* **Emulator:** Pixel 7 API Profile (Android)

## Debug Controls

Navigate to **Profile > Debug** in the app to simulate edge cases and failure states during testing. All toggles reset automatically upon restarting the app.

| Switch | Behavior |
| --- | --- |
| **Make the dashboard fail to load** | Forces the next initial load or pull-to-refresh to fail, rendering the error view with a retry action. |
| **Make the liveness check fail** | Forces the selfie liveness check to fail on its second prompt, routing to the failure state. |
| **Make the card not eligible for wallet** | Rejects the next wallet provisioning attempt with an ineligibility notice. |

**OTP Verification Rules:** Any 6-digit code is accepted except `000000`. Entering three consecutive invalid codes routes to the verification failure screen.

## Architecture & Patterns

```text
lib/
  core/       Shared utilities: validators, formatters, settings, security, debug flags
  data/       Mock repository implementations, DTOs, Riverpod providers
  domain/     Domain models and abstract interfaces (repositories, wallet service)
  features/   Feature-first modules: dashboard, card, wallet, identity,
              activity, settings, gallery, shell
packages/
  wm_ui/      Design tokens, theme extensions, and reusable UI components
```

* **Repository Pattern:** UI layers and providers depend strictly on abstract interfaces like `DashboardRepository`. The mock implementation reads bundled JSON after a simulated 900 ms network delay. Swapping in a live API client requires changes only in `providers.dart`.
* **DTO to Domain Mapping:** Data Transfer Objects mirror raw JSON structures (`snake_case`, string primitives) and map cleanly to strongly typed domain models (`DateTime`, typed enums). Unrecognized enum values throw explicitly rather than falling back silently.
* **State Management (Riverpod):** Uses `AsyncValue` to represent loading, error, and data states consistently across asynchronous flows, while making dependencies trivial to override in widget tests. Automatic retries are disabled so error states remain inspectable.
* **Abstracted Platform Services:** Biometric authentication, file picking, wallet provisioning, and encrypted storage sit behind clean interfaces, decoupling business logic and tests from platform plugins.
* **Decoupled Liveness State Machine:** `LivenessSession` has zero dependency on camera hardware. It advances via elapsed time passed through `tick()`, enabling deterministic unit testing for timeouts, passes, and failures using simulated clocks.
* **Centralized Design Tokens:** Colors (`ThemeExtension`), typography, spacing, radii, touch targets, and motion curves live in `packages/wm_ui/lib/src/tokens`.
* **Integer-Based Currency:** All monetary values are stored and calculated as integer cents to prevent floating-point rounding errors.

## Security & Privacy

* **Encrypted Image Storage:** Captured identity documents and selfies are encrypted in memory using **AES-256-GCM** prior to disk writes. A random encryption key is generated on first use and persisted exclusively in hardware-backed storage (Android Keystore / iOS Keychain). Only the nonce, ciphertext, and authentication tag touch disk—verified via unit tests asserting plaintext bytes never appear in stored files.
* **Automatic Cleanup:** Temporary encrypted captures are wiped immediately upon flow submission, when the identity flow provider is disposed (abandoned), or via `deleteAll()`, which also purges the encryption key.
* **Sensitive Card Data Protection:** Card numbers remain masked by default. Tapping **Show details** triggers device biometric or passcode authentication, reveals sample card credentials for 30 seconds, and automatically re-masks them. Credentials also mask immediately if the app moves to the background. Card data and raw image bytes are excluded from all logs.
* **Just-in-Time Permissions:** Camera permissions are requested only after displaying a clear contextual explanation, with dedicated fallback flows for denied, permanently denied (deep-linking to system settings), and camera-unavailable states.

## Performance

* **Virtualized Lists:** The 1,000-item transaction history renders lazily via `ListView.builder` with stable row keys to maintain smooth scrolling and minimal memory overhead.
* **Bundled Typography:** The `Poppins` font family is packaged locally under `assets/fonts` to eliminate network font-fetching latency and layout shifts.

## Dependencies

| Package | Purpose | Rationale | Removal Impact |
| --- | --- | --- | --- |
| `flutter_riverpod` | State management & DI | Cleanly models async states via `AsyncValue` and simplifies test overrides. | **High:** Core to all screens and providers. |
| `shared_preferences` | Local key-value persistence | Lightweight storage for theme mode and balance visibility preferences. | **Low:** Isolated to two settings providers. |
| `local_auth` | Biometric / passcode auth | Low-level primitive required before revealing sensitive card credentials. | **Low:** Isolated behind a single service interface. |
| `camera` | Live camera preview & capture | Powers document photography and selfie liveness capture. | **Medium:** Flows fall back to simulated capture. |
| `permission_handler` | Runtime permission checks | Handles denied/permanently denied camera states and settings redirects. | **Low:** Isolated to a single permission wrapper. |
| `file_picker` | Document & gallery selection | Supports JPG, PNG, and PDF selection in one package without needing `image_picker`. | **Low:** Isolated behind a single service interface. |
| `flutter_secure_storage` | Cryptographic key storage | Secures AES keys inside Android Keystore and iOS Keychain. | **Low:** Isolated to the encrypted storage service. |
| `cryptography` | AES-256-GCM encryption | Audited cryptographic library avoiding custom crypto implementations. | **Low:** Isolated to the encrypted storage service. |
| `path_provider` | Filesystem path resolution | Resolves the app-private support directory for encrypted temporary files. | **Low:** Single function call. |
| `wm_ui` (local) | Design system & widgets | Encapsulates brand tokens, themes, and reusable UI components. | **N/A:** Internal workspace package. |

No third-party UI kits, component libraries, or external KYC/liveness SDKs are used.

## Design System & Accessibility

* **Tokens & Rhythm:** Built on a 4 pt spacing grid, standardized radii (`8 px` inputs, `12 px` cards, `999 px` pills), minimum `48 px` touch targets, and `200 ms` ease-out transitions that respect OS reduce-motion preferences.
* **Color & Contrast:** Deep teal primary brand accents paired with neutral light and dark surface palettes. Automated unit tests in `packages/wm_ui` validate all 28 semantic text-on-background pairs against **WCAG AA (4.5:1)** contrast ratios across both themes.
* **Dynamic Theme Support:** Defaults to system appearance with a persistent manual override under **Profile**.
* **Screen Reader & Scaling Support:** Interactive elements include explicit semantic labels, live regions announce asynchronous state changes, list rows expand vertically under large system font scales without text clipping, and liveness prompts are announced aloud alongside haptic cues.
* **Component Gallery:** Accessible via **Profile > Design**, showcasing every `wm_ui` component across interactive states in both light and dark modes.
* **Wallet Provisioning Buttons:** Styled to match Apple Pay and Google Pay platform guidelines (high-contrast black pill/rectangle with platform typography and "Add to Apple Wallet" / "Add to Google Wallet" copy).

## UX Design Rationale

### Core Principles

* **Progressive Disclosure:** Sensitive card credentials remain hidden behind authentication, and identity verification breaks a complex multi-step flow into single-purpose screens with clear step indicators.
* **Fitts's Law:** Primary actions use full-width `52 px` buttons positioned within comfortable thumb reach, while all interactive controls maintain at least a `48 px` hit area.
* **Jakob's Law:** Familiar fintech navigation (`Home`, `Cards`, `Activity`, `Profile`) and standard card-action layouts minimize user learning curves.
* **Nielsen's Heuristics:**
  * *Visibility of system status:* Live OTP resend countdowns, credential auto-hide timers (`Hides automatically in 0:29`), and liveness progress rings.
  * *Error prevention:* Primary CTAs remain disabled until inputs pass validation and required terms are accepted.
  * *Recognition over recall:* Persistent card summaries remain visible throughout wallet provisioning steps.

### Deliberate Design Trade-offs

* **Platform Wallet Styling vs. Brand Consistency:** Wallet buttons intentionally depart from the app's teal palette to adhere to Apple and Google visual standards, prioritizing user recognition and institutional trust at the point of provisioning.
* **Physical Card Proportions vs. Reflow:** The virtual card component maintains fixed dark artwork across themes and caps text scaling at `120%` to preserve physical card legibility, while exposing full unscaled details to screen readers.
* **Multi-Sensory Liveness Cues:** Liveness prompts pair visual progress indicators with screen reader announcements and haptic feedback so verification is not solely reliant on sight.
* **Swipeable Card Pager & Category Iconography:** Implemented an interactive card carousel with page indicators and distinct category icons on activity rows to improve visual scannability across multiple accounts and dense transaction lists.

## Assumptions & Known Limitations

* **Mocked Profile & Data:** Demo user details and avatar assets are bundled in `assets/data/dashboard.json` and can be swapped directly to reflect different test personas.
* **Session-Scoped State:** Wallet provisioning status and identity verification states persist in memory for the active session and reset on app restart.
* **Simulated Credentials & OTP:** Revealed card numbers, CVVs, and SMS OTP dispatches are simulated locally; no real SMS messages are sent.
* **Front Camera Fallback on Samsung Galaxy A06:** On the SM-A065F, `camera_android_camerax` throws an internal null-check exception during front-camera initialization. The app detects this failure gracefully and falls back to a simulated camera preview so the liveness flow remains testable end-to-end. Rear-camera document capture and file uploads operate normally.
* **Placeholder Elements:** The dashboard notification bell and secondary demo card serve as UI placeholders, and iOS builds have not yet been verified on Apple hardware.
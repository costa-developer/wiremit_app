# Decisions log

- 2026-12-10: Started project. Flutter stable (3.50.1), Dart sound null safety, Android + iOS targets only (no web/desktop).
- 2026-12-10: Developing and testing on the Android emulator (Pixel 7). Skipping Xcode to save time.
- 2026-12-10: Poppins Regular/Medium/SemiBold bundled as assets; no runtime font fetching.
- 2026-12-10: Components and design tokens live in their own package, packages/wm_ui, so every component reads from one place.
- 2026-12-10: Tokens use a ThemeExtension (WmColors) so light/dark switch automatically. Palette is deep teal, based on the supplied mockups.
- 2026-12-10: Added unit tests that check every text/background pair against WCAG AA (4.5:1). All 28 pass in light and dark.
- 2026-12-11: Kept package:flutter/material.dart although the analyzer marks it deprecated (Material is moving to material_ui). It still works on 3.50.1; revisit only if time allows.
- 2026-12-11: Wallet button deliberately ignores brand tokens (Apple and Google require their own look and wording). Card tile artwork is the same in light and dark. Money is held as integer cents.
- 2026-12-11: Wallet button deliberately ignores brand tokens (Apple and Google require their own look and wording). Card tile artwork is the same in light and dark. Money is held as integer cents.
- 2026-12-11: State management is Riverpod (AsyncValue gives loading/error/data states; easy to fake in tests). shared_preferences stores the theme mode and the hide-balance choice.

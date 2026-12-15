# AI usage

I used Claude (Anthropic) as an AI assistant while building this practical.
This file logs what I used it for and what I changed, updated as I go.

- 2026-12-10: Claude walked me through installing the Flutter and Android toolchain and creating the project, giving me the terminal commands one at a time.
- 2026-12-10: I used to Claude write the design token files (colours, layout, typography, theme) and the WCAG contrast test in packages/wm_ui, and suggested bundling Poppins. I ran and verified them in the terminal.
- 2026-12-11:I used  Gemini to write the WmButton and WmStatusChip components in packages/wm_ui. I ran, analyzed and committed them.
- 2026-12-11:I used  Gemini to write the amount display, wallet button, card tile, list row, segmented control, code input, camera frame, step indicator and the money formatter with its tests. I ran, analyzed and committed each one.
- 2026-12-11: Claude wrote the amount display, wallet button, card tile, list row, segmented control, code input, camera frame, step indicator and the money formatter with its tests. I ran, analyzed and committed each one.
- 2026-12-11: I used  Claude to write the app shell: main.dart, app.dart and the settings providers (theme mode and hide balance). I ran it on the emulator.
- 2026-12-11: I used Claude to write the sample dashboard.json and the activity generator script. I ran it and checked it produced 1,000 items.
- 2026-12-11: I used Claude to write the domain models and DTOs (JSON to domain mapping). Unknown enum values throw instead of defaulting. I ran the analyzer on them.
- 2026-12-11:I used  Claude to write the dashboard and activity providers. I ran the analyzer on them.
- 2026-12-11: I used Claude write the WmSkeleton loading component (pulsing placeholder, still under reduce motion). I ran the analyzer on it.
- 2026-12-11: To to design the dashboard I used framer and generated the designes with Gemini which is much better with visiuls than claude.
- 2026-12-11: I gave gemini step by step and direct instriction to make the card details screen and its providers (reveal timer, freeze, switches, limits sheet).
- 2026-12-15: I used Gemine Hydrogen to  write the component gallery screen, the bottom navigation shell, the activity list and the profile and debug settings screen.
- 2026-12-15: Claude also helped with: fixing the Android launch problem (Kotlin plugin, compileSdk 37), the card pager with dots, the redesigned identity banner and card face (WmCardTile), the notification bell, activity category icons and amounts, extra demo data, screenshots, and camera start retries. I reviewed and ran each change on my phone.
- 2026-12-15: Claude wrote the widget tests (dashboard loaded and error-with-retry), the golden test for the status chips, and the CI workflow.

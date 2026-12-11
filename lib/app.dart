import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import 'core/settings/settings_providers.dart';

class WiremitApp extends ConsumerWidget {
  const WiremitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Wiremit',
      debugShowCheckedModeBanner: false,
      theme: WmTheme.light,
      darkTheme: WmTheme.dark,
      themeMode: themeMode,
      home: const _PlaceholderHome(),
    );
  }
}

/// Temporary home screen, replaced by the real dashboard later.
class _PlaceholderHome extends StatelessWidget {
  const _PlaceholderHome();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(WmSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const WmAmountDisplay(minorUnits: 124050),
              const SizedBox(height: WmSpacing.lg),
              const WmStatusChip(status: WmStatus.active),
              const SizedBox(height: WmSpacing.lg),
              WmButton(label: 'Primary button', onPressed: () {}),
            ],
          ),
        ),
      ),
    );
  }
}

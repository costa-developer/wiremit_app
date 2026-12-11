import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import 'core/settings/settings_providers.dart';
import 'features/dashboard/dashboard_screen.dart';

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
      // The three callbacks are wired as each flow is built.
      home: DashboardScreen(
        onStartVerification: () {},
        onManageCard: () {},
        onSeeAllActivity: () {},
      ),
    );
  }
}

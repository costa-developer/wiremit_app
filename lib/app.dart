import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import 'core/settings/settings_providers.dart';
import 'features/card/card_details_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/identity/identity_flow_screen.dart';
import 'features/wallet/wallet_flow_screen.dart';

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
      // Builder gives us a context that sits below the Navigator.
      home: Builder(
        builder: (context) => DashboardScreen(
          onStartVerification: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const IdentityFlowScreen()),
          ),
          onManageCard: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (cardContext) => CardDetailsScreen(
                onAddToWallet: () => Navigator.of(cardContext).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const WalletFlowScreen(),
                  ),
                ),
              ),
            ),
          ),
          onSeeAllActivity: () {},
        ),
      ),
    );
  }
}

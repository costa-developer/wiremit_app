import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

import '../activity/activity_screen.dart';
import '../card/card_details_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../identity/identity_flow_screen.dart';
import '../settings/settings_screen.dart';
import '../wallet/wallet_flow_screen.dart';

/// Bottom navigation: Home, Cards, Activity, Profile. Only the current tab
/// is built, so leaving the Cards tab hides any revealed card details.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.onOpenGallery});

  final VoidCallback? onOpenGallery;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  void _push(Widget screen) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final c = context.wm;

    final body = switch (_index) {
      0 => DashboardScreen(
          onStartVerification: () => _push(const IdentityFlowScreen()),
          onManageCard: () => _select(1),
          onSeeAllActivity: () => _select(2),
        ),
      1 => CardDetailsScreen(
          onAddToWallet: () => _push(const WalletFlowScreen()),
        ),
      2 => const ActivityScreen(),
      _ => SettingsScreen(onOpenGallery: widget.onOpenGallery),
    };

    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: c.surface,
          indicatorColor: c.neutralContainer,
          surfaceTintColor: Colors.transparent,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return WmTypography.caption.copyWith(
              color: selected ? c.primary : c.textSecondary,
              fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              size: WmSizes.icon,
              color: selected ? c.primary : c.textSecondary,
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.credit_card_outlined),
              label: 'Cards',
            ),
            NavigationDestination(
              icon: Icon(Icons.history),
              label: 'Activity',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

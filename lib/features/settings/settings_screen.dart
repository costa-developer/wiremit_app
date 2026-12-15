import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/debug/debug_flags.dart';
import '../../core/settings/settings_providers.dart';
import '../dashboard/dashboard_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, this.onOpenGallery});

  /// Opens the component gallery. The row is hidden when this is null.
  final VoidCallback? onOpenGallery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.wm;
    final customer = ref.watch(dashboardProvider).value?.customer;
    final themeMode = ref.watch(themeModeProvider);
    final hideBalance = ref.watch(hideBalanceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(WmSpacing.screen),
          children: [
            if (customer != null)
              Row(
                children: [
                  WmInitialsAvatar(
                    name: customer.fullName,
                    size: 56,
                    image: const AssetImage('assets/images/tendai.jpg'),
                  ),
                  const SizedBox(width: WmSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.fullName,
                          style: WmTypography.heading
                              .copyWith(color: c.textPrimary),
                        ),
                        Text(
                          customer.phoneMasked,
                          style: WmTypography.caption
                              .copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            const SizedBox(height: WmSpacing.xl),
            const _SectionLabel('APPEARANCE'),
            const SizedBox(height: WmSpacing.sm),
            WmSegmentedControl(
              semanticLabel: 'Theme',
              labels: const ['System', 'Light', 'Dark'],
              selectedIndex: ThemeMode.values.indexOf(themeMode),
              onChanged: (i) =>
                  ref.read(themeModeProvider.notifier).set(ThemeMode.values[i]),
            ),
            const SizedBox(height: WmSpacing.xl),
            const _SectionLabel('PRIVACY'),
            _SwitchRow(
              label: 'Hide balance',
              value: hideBalance,
              onChanged: (_) => ref.read(hideBalanceProvider.notifier).toggle(),
            ),
            const SizedBox(height: WmSpacing.xl),
            const _SectionLabel('DEBUG'),
            const SizedBox(height: WmSpacing.xs),
            Text(
              'Switches for reviewing error states. They reset when the app '
              'restarts.',
              style: WmTypography.caption.copyWith(color: c.textSecondary),
            ),
            _SwitchRow(
              label: 'Make the dashboard fail to load',
              hint: 'Then pull to refresh on Home.',
              value: ref.watch(simulateDashboardFailureProvider),
              onChanged:
                  ref.read(simulateDashboardFailureProvider.notifier).set,
            ),
            Divider(height: 1, color: c.border),
            _SwitchRow(
              label: 'Make the liveness check fail',
              hint: 'Applies to the next selfie check.',
              value: ref.watch(simulateLivenessFailureProvider),
              onChanged:
                  ref.read(simulateLivenessFailureProvider.notifier).set,
            ),
            Divider(height: 1, color: c.border),
            _SwitchRow(
              label: 'Make the card not eligible for wallet',
              hint: 'Applies to the next Add to wallet.',
              value: ref.watch(simulateWalletNotEligibleProvider),
              onChanged:
                  ref.read(simulateWalletNotEligibleProvider.notifier).set,
            ),
            if (onOpenGallery != null) ...[
              const SizedBox(height: WmSpacing.xl),
              const _SectionLabel('DESIGN'),
              WmListRow(
                title: 'Component gallery',
                subtitle: 'Every component, in light and dark',
                trailing: Icon(Icons.chevron_right, color: c.textSecondary),
                onTap: onOpenGallery,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: WmTypography.caption.copyWith(
          color: context.wm.textSecondary,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final String? hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: WmSizes.minTouchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: WmSpacing.xs),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: WmTypography.body.copyWith(color: c.textPrimary),
                    ),
                    if (hint != null)
                      Text(
                        hint!,
                        style: WmTypography.caption
                            .copyWith(color: c.textSecondary),
                      ),
                  ],
                ),
              ),
              Switch(
                value: value,
                onChanged: onChanged,
                activeTrackColor: c.primary,
                activeThumbColor: c.onPrimary,
                inactiveTrackColor: c.neutralContainer,
                inactiveThumbColor: c.textSecondary,
                trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

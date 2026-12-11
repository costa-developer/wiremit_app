import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/security/device_auth_service.dart';
import '../../domain/models.dart';
import '../dashboard/dashboard_providers.dart';
import 'card_providers.dart';

class CardDetailsScreen extends ConsumerStatefulWidget {
  const CardDetailsScreen({super.key, required this.onAddToWallet});

  final VoidCallback onAddToWallet;

  @override
  ConsumerState<CardDetailsScreen> createState() => _CardDetailsScreenState();
}

class _CardDetailsScreenState extends ConsumerState<CardDetailsScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Hide card details as soon as the app leaves the foreground, so they
  // never show in the app switcher.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      ref.read(cardRevealProvider.notifier).hide();
    }
  }

  Future<void> _toggleDetails() async {
    final notifier = ref.read(cardRevealProvider.notifier);
    if (ref.read(cardRevealProvider).visible) {
      notifier.hide();
      return;
    }
    final result = await notifier.reveal();
    if (!mounted) return;
    final message = switch (result) {
      AuthResult.success => null,
      AuthResult.failed =>
        'We could not confirm it is you. Your card details stay hidden.',
      AuthResult.unavailable =>
        'Set up a screen lock on this device to view card details.',
    };
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  void _showLimits() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.wm.surface,
      builder: (_) => const _LimitsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final card = ref.watch(dashboardProvider).value?.card;
    final reveal = ref.watch(cardRevealProvider);
    final controls = ref.watch(cardControlsProvider);
    final secrets = ref.watch(cardSecretsProvider);
    final controlsNotifier = ref.read(cardControlsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Your card')),
      body: SafeArea(
        child: card == null
            ? const Padding(
                padding: EdgeInsets.all(WmSpacing.screen),
                child: WmSkeleton(height: 200, radius: WmRadius.card),
              )
            : ListView(
                padding: const EdgeInsets.all(WmSpacing.screen),
                children: [
                  AnimatedOpacity(
                    duration: WmMotion.of(context),
                    opacity: controls.frozen ? 0.5 : 1,
                    child: WmCardTile(
                      last4: card.last4,
                      holderName: card.holderName,
                      expiry: card.expiryLabel,
                      revealedNumber: reveal.visible ? secrets.number : null,
                    ),
                  ),
                  if (reveal.visible) ...[
                    const SizedBox(height: WmSpacing.md),
                    _RevealedDetails(
                      secrets: secrets,
                      expiry: card.expiryLabel,
                      secondsLeft: reveal.secondsLeft,
                    ),
                  ],
                  const SizedBox(height: WmSpacing.xl),
                  Row(
                    children: [
                      Expanded(
                        child: _CardAction(
                          icon: Icons.ac_unit,
                          label: controls.frozen ? 'Unfreeze' : 'Freeze',
                          active: controls.frozen,
                          onTap: () =>
                              controlsNotifier.setFrozen(!controls.frozen),
                        ),
                      ),
                      Expanded(
                        child: _CardAction(
                          icon: reveal.visible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          label:
                              reveal.visible ? 'Hide details' : 'Show details',
                          active: reveal.visible,
                          onTap: _toggleDetails,
                        ),
                      ),
                      Expanded(
                        child: _CardAction(
                          icon: Icons.tune,
                          label: 'Limits',
                          onTap: _showLimits,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: WmSpacing.xl),
                  if (card.isInWallet)
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: WmSizes.icon,
                          color: c.success,
                        ),
                        const SizedBox(width: WmSpacing.sm),
                        Expanded(
                          child: Text(
                            'Ready to pay with your phone',
                            style: WmTypography.body
                                .copyWith(color: c.textPrimary),
                          ),
                        ),
                        WmStatusChip(
                          status: WmStatus.active,
                          label: card.walletStatus == WalletStatus.appleWallet
                              ? 'In Apple Wallet'
                              : 'In Google Wallet',
                        ),
                      ],
                    )
                  else ...[
                    WmWalletButton(
                      provider: WmWalletProvider.forCurrentPlatform(),
                      onPressed: controls.frozen ? null : widget.onAddToWallet,
                    ),
                    if (controls.frozen)
                      Padding(
                        padding: const EdgeInsets.only(top: WmSpacing.sm),
                        child: Text(
                          'Unfreeze your card to add it to a wallet.',
                          textAlign: TextAlign.center,
                          style: WmTypography.caption
                              .copyWith(color: c.textSecondary),
                        ),
                      ),
                  ],
                  const SizedBox(height: WmSpacing.xl),
                  Semantics(
                    header: true,
                    child: Text(
                      'CARD',
                      style: WmTypography.caption.copyWith(
                        color: c.textSecondary,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: WmSpacing.sm),
                  _InfoRow(
                    label: 'Status',
                    trailing: controls.frozen
                        ? const WmStatusChip(
                            status: WmStatus.cancelled,
                            label: 'Frozen',
                          )
                        : const WmStatusChip(status: WmStatus.active),
                  ),
                  Divider(height: 1, color: c.border),
                  _SwitchRow(
                    label: 'Contactless payments',
                    value: controls.contactless,
                    onChanged: controlsNotifier.setContactless,
                  ),
                  Divider(height: 1, color: c.border),
                  _SwitchRow(
                    label: 'Online payments',
                    value: controls.online,
                    onChanged: controlsNotifier.setOnline,
                  ),
                ],
              ),
      ),
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(WmRadius.card),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: WmSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: WmMotion.of(context),
                curve: WmMotion.curve,
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active ? c.primary : c.surface,
                  border: Border.all(color: active ? c.primary : c.border),
                ),
                child: Icon(
                  icon,
                  size: WmSizes.icon,
                  color: active ? c.onPrimary : c.textPrimary,
                ),
              ),
              const SizedBox(height: WmSpacing.sm),
              Text(
                label,
                textAlign: TextAlign.center,
                style: WmTypography.caption.copyWith(color: c.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RevealedDetails extends StatelessWidget {
  const _RevealedDetails({
    required this.secrets,
    required this.expiry,
    required this.secondsLeft,
  });

  final CardSecrets secrets;
  final String expiry;
  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final style = WmTypography.body.copyWith(
      color: c.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final seconds = secondsLeft.toString().padLeft(2, '0');

    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: WmSpacing.xs),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: WmTypography.body.copyWith(color: c.textSecondary),
                ),
              ),
              Text(value, style: style),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.all(WmSpacing.lg),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.card),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row('Card number', secrets.number),
          row('Expires', expiry),
          row('CVV', secrets.cvv),
          const SizedBox(height: WmSpacing.sm),
          Text(
            'Hides automatically in 0:$seconds',
            style: WmTypography.caption.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.trailing});

  final String label;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: WmSizes.minTouchTarget),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: WmTypography.body.copyWith(color: c.textPrimary),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: WmSizes.minTouchTarget),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: WmTypography.body.copyWith(color: c.textPrimary),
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
    );
  }
}

class _LimitsSheet extends StatelessWidget {
  const _LimitsSheet();

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    Widget amount(int cents) => Text(
          MoneyFormatter.format(cents),
          style: WmTypography.body.copyWith(
            color: c.textPrimary,
            fontWeight: FontWeight.w500,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          WmSpacing.screen,
          0,
          WmSpacing.screen,
          WmSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Card limits',
              style: WmTypography.title.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: WmSpacing.xs),
            Text(
              'These are the most you can spend with this card.',
              style: WmTypography.caption.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: WmSpacing.lg),
            WmListRow(title: 'Daily spending', trailing: amount(100000)),
            Divider(height: 1, color: c.border),
            WmListRow(title: 'Online purchases', trailing: amount(50000)),
            Divider(height: 1, color: c.border),
            WmListRow(title: 'Cash withdrawals', trailing: amount(30000)),
          ],
        ),
      ),
    );
  }
}

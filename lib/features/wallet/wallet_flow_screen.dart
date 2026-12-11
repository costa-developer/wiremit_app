import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../domain/models.dart';
import '../dashboard/dashboard_providers.dart';
import 'wallet_flow.dart';

class WalletFlowScreen extends ConsumerStatefulWidget {
  const WalletFlowScreen({super.key});

  @override
  ConsumerState<WalletFlowScreen> createState() => _WalletFlowScreenState();
}

class _WalletFlowScreenState extends ConsumerState<WalletFlowScreen> {
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _showTerms() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: context.wm.surface,
      builder: (_) => const _TermsSheet(),
    );
  }

  void _backToStart() =>
      Navigator.of(context).popUntil((route) => route.isFirst);

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(walletFlowProvider);
    final notifier = ref.read(walletFlowProvider.notifier);
    final dashboard = ref.watch(dashboardProvider).value;
    final platform = WmWalletProvider.forCurrentPlatform();
    final walletName =
        platform == WmWalletProvider.apple ? 'Apple Wallet' : 'Google Wallet';

    // A wrong code clears the boxes so the user can type again.
    ref.listen(walletFlowProvider.select((s) => s.attemptsLeft), (prev, next) {
      if (prev != null && next < prev) _code.clear();
    });

    final card = dashboard?.card;
    final phone = dashboard?.customer.phoneMasked ?? '';

    final Widget body;
    if (card == null) {
      body = const SizedBox.shrink();
    } else {
      body = switch (flow.step) {
        WalletStep.confirm => _ConfirmView(
            key: const ValueKey('confirm'),
            card: card,
            phone: phone,
            flow: flow,
            controller: _code,
            onChanged: (_) => notifier.clearError(),
            onResend: notifier.resend,
            onTerms: notifier.setTerms,
            onOpenTerms: _showTerms,
            onSubmit: () => notifier.submit(_code.text),
            onCancel: () => Navigator.of(context).pop(),
          ),
        WalletStep.adding => _AddingView(
            key: const ValueKey('adding'),
            card: card,
            walletName: walletName,
          ),
        WalletStep.added => _AddedView(
            key: const ValueKey('added'),
            card: card,
            walletName: walletName,
            onDone: _backToStart,
          ),
        WalletStep.failed => _FailedView(
            key: const ValueKey('failed'),
            failure: flow.failure ?? WalletFailure.notEligible,
            walletName: walletName,
            onTryAgain: () {
              _code.clear();
              ref.invalidate(walletFlowProvider);
            },
            onBack: () => Navigator.of(context).pop(),
          ),
      };
    }

    final stepNumber = switch (flow.step) {
      WalletStep.confirm => 1,
      WalletStep.adding => 2,
      WalletStep.added => 3,
      WalletStep.failed => 0,
    };
    final stepLabel = switch (flow.step) {
      WalletStep.confirm => "Confirm it's you",
      WalletStep.adding => 'Adding your card',
      WalletStep.added => 'Done',
      WalletStep.failed => '',
    };

    return PopScope(
      canPop: flow.step != WalletStep.adding,
      child: Scaffold(
        appBar: AppBar(
          title: Text(platform.label),
          automaticallyImplyLeading: flow.step == WalletStep.confirm,
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (stepNumber > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    WmSpacing.screen,
                    WmSpacing.sm,
                    WmSpacing.screen,
                    0,
                  ),
                  child: WmStepIndicator(
                    current: stepNumber,
                    total: 3,
                    label: stepLabel,
                  ),
                ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: WmMotion.of(context),
                  child: body,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardSummary extends StatelessWidget {
  const _CardSummary({required this.card});

  final WiremitCard card;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Container(
      padding: const EdgeInsets.all(WmSpacing.md),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.card),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: WmCardTile(
              last4: card.last4,
              holderName: card.holderName,
              expiry: card.expiryLabel,
              compact: true,
            ),
          ),
          const SizedBox(width: WmSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Wiremit ${card.brand} •••• ${card.last4}',
                  style: WmTypography.body.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${card.holderName} • Expires ${card.expiryLabel}',
                  style:
                      WmTypography.caption.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmView extends StatelessWidget {
  const _ConfirmView({
    super.key,
    required this.card,
    required this.phone,
    required this.flow,
    required this.controller,
    required this.onChanged,
    required this.onResend,
    required this.onTerms,
    required this.onOpenTerms,
    required this.onSubmit,
    required this.onCancel,
  });

  final WiremitCard card;
  final String phone;
  final WalletFlowState flow;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onResend;
  final ValueChanged<bool> onTerms;
  final VoidCallback onOpenTerms;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;

  String get _timer {
    final s = flow.resendSeconds;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(WmSpacing.screen),
            children: [
              _CardSummary(card: card),
              const SizedBox(height: WmSpacing.xl),
              Semantics(
                header: true,
                child: Text(
                  "Confirm it's you",
                  style: WmTypography.title.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: WmSpacing.sm),
              Text(
                'We sent a 6-digit code to $phone.',
                style: WmTypography.body.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: WmSpacing.lg),
              WmCodeInput(
                controller: controller,
                autofocus: true,
                label: 'Verification code',
                errorText: flow.errorText,
                onChanged: onChanged,
              ),
              const SizedBox(height: WmSpacing.md),
              if (flow.resendSeconds > 0)
                Text(
                  'Resend code in $_timer',
                  style:
                      WmTypography.caption.copyWith(color: c.textSecondary),
                )
              else
                Align(
                  alignment: Alignment.centerLeft,
                  child: WmButton(
                    label: 'Resend code',
                    onPressed: onResend,
                    variant: WmButtonVariant.text,
                    expand: false,
                  ),
                ),
              const SizedBox(height: WmSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Semantics(
                    label: 'I agree to the card terms for digital wallets',
                    checked: flow.termsAccepted,
                    excludeSemantics: true,
                    onTap: () => onTerms(!flow.termsAccepted),
                    child: SizedBox(
                      width: WmSizes.minTouchTarget,
                      height: WmSizes.minTouchTarget,
                      child: Checkbox(
                        value: flow.termsAccepted,
                        onChanged: (v) => onTerms(v ?? false),
                        activeColor: c.primary,
                        checkColor: c.onPrimary,
                        side: BorderSide(
                          color: c.textSecondary,
                          width: WmSizes.iconStroke,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'I agree to the ',
                          style: WmTypography.body
                              .copyWith(color: c.textPrimary),
                        ),
                        Semantics(
                          link: true,
                          child: InkWell(
                            onTap: onOpenTerms,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: WmSizes.minTouchTarget,
                              ),
                              child: Align(
                                widthFactor: 1,
                                child: Text(
                                  'card terms for digital wallets',
                                  style: WmTypography.body.copyWith(
                                    color: c.primary,
                                    decoration: TextDecoration.underline,
                                    decorationColor: c.primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            WmSpacing.screen,
            WmSpacing.sm,
            WmSpacing.screen,
            WmSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) => WmButton(
                  label: 'Verify and add card',
                  onPressed: value.text.length == 6 && flow.termsAccepted
                      ? onSubmit
                      : null,
                ),
              ),
              WmButton(
                label: 'Cancel',
                onPressed: onCancel,
                variant: WmButtonVariant.text,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AddingView extends StatelessWidget {
  const _AddingView({
    super.key,
    required this.card,
    required this.walletName,
  });

  final WiremitCard card;
  final String walletName;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(WmSpacing.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 240,
              child: WmCardTile(
                last4: card.last4,
                holderName: card.holderName,
                expiry: card.expiryLabel,
              ),
            ),
            const SizedBox(height: WmSpacing.xl),
            Semantics(
              liveRegion: true,
              child: Text(
                'Adding your card to $walletName',
                textAlign: TextAlign.center,
                style: WmTypography.title.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: WmSpacing.sm),
            Text(
              'This takes a few seconds. Please keep the app open.',
              textAlign: TextAlign.center,
              style: WmTypography.body.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: WmSpacing.xl),
            ClipRRect(
              borderRadius: BorderRadius.circular(WmRadius.pill),
              child: LinearProgressIndicator(
                minHeight: 4,
                color: c.primary,
                backgroundColor: c.border,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.message,
    required this.actions,
    this.extra,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String message;
  final List<Widget> actions;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(WmSpacing.screen),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: iconBackground,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 44, color: iconColor),
                    ),
                  ),
                  const SizedBox(height: WmSpacing.xl),
                  Semantics(
                    liveRegion: true,
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style:
                          WmTypography.title.copyWith(color: c.textPrimary),
                    ),
                  ),
                  const SizedBox(height: WmSpacing.sm),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style:
                        WmTypography.body.copyWith(color: c.textSecondary),
                  ),
                  if (extra != null) ...[
                    const SizedBox(height: WmSpacing.lg),
                    extra!,
                  ],
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            WmSpacing.screen,
            WmSpacing.sm,
            WmSpacing.screen,
            WmSpacing.sm,
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: actions),
        ),
      ],
    );
  }
}

class _AddedView extends StatelessWidget {
  const _AddedView({
    super.key,
    required this.card,
    required this.walletName,
    required this.onDone,
  });

  final WiremitCard card;
  final String walletName;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return _ResultView(
      icon: Icons.check,
      iconColor: c.success,
      iconBackground: c.successContainer,
      title: 'Card added',
      message: 'Your Wiremit ${card.brand} •••• ${card.last4} is ready in '
          '$walletName. Hold your phone near a reader to pay.',
      extra: WmStatusChip(
        status: WmStatus.active,
        label: 'In $walletName',
      ),
      actions: [WmButton(label: 'Done', onPressed: onDone)],
    );
  }
}

class _FailedView extends StatelessWidget {
  const _FailedView({
    super.key,
    required this.failure,
    required this.walletName,
    required this.onTryAgain,
    required this.onBack,
  });

  final WalletFailure failure;
  final String walletName;
  final VoidCallback onTryAgain;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final tooMany = failure == WalletFailure.tooManyAttempts;
    return _ResultView(
      icon: Icons.error_outline,
      iconColor: c.error,
      iconBackground: c.errorContainer,
      title: tooMany ? 'Too many incorrect codes' : 'We could not add your card',
      message: tooMany
          ? 'For your security we stopped this attempt. Your card is safe and '
              'nothing was added. Try again with a new code, or contact '
              'support if the code does not arrive.'
          : 'Your card is not eligible for $walletName right now. Nothing was '
              'added and you were not charged. You can keep using your card '
              'online, or contact support for help.',
      actions: [
        WmButton(label: 'Try again', onPressed: onTryAgain),
        WmButton(
          label: 'Back to card',
          onPressed: onBack,
          variant: WmButtonVariant.text,
        ),
      ],
    );
  }
}

class _TermsSheet extends StatelessWidget {
  const _TermsSheet();

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    Widget point(String text) => Padding(
          padding: const EdgeInsets.only(bottom: WmSpacing.md),
          child: Text(
            text,
            style: WmTypography.body.copyWith(color: c.textPrimary),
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
              'Card terms for digital wallets',
              style: WmTypography.title.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: WmSpacing.lg),
            point('Your card works in the wallet the same way it works as a '
                'plastic card, with the same limits and fees.'),
            point('If your phone is lost or stolen, freeze your card in the '
                'Wiremit app straight away.'),
            point('You can remove your card from the wallet at any time. '
                'Removing it does not close your Wiremit card.'),
            point('This is sample text for the practical, not real terms.'),
          ],
        ),
      ),
    );
  }
}

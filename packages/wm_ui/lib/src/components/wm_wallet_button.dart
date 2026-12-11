import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';

import '../tokens/wm_layout.dart';

enum WmWalletProvider {
  apple('Add to Apple Wallet'),
  google('Add to Google Wallet');

  const WmWalletProvider(this.label);
  final String label;

  /// Apple Wallet on iOS, Google Wallet everywhere else.
  static WmWalletProvider forCurrentPlatform() {
    return defaultTargetPlatform == TargetPlatform.iOS
        ? WmWalletProvider.apple
        : WmWalletProvider.google;
  }
}

/// Add-to-wallet button. Colours and wording follow each platform's own
/// guidelines, so they intentionally do not come from the brand tokens.
/// Sizes and spacing still come from the layout tokens.
class WmWalletButton extends StatelessWidget {
  const WmWalletButton({
    super.key,
    required this.provider,
    required this.onPressed,
  });

  final WmWalletProvider provider;
  final VoidCallback? onPressed;

  static const Color _black = Color(0xFF000000);
  static const Color _white = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isApple = provider == WmWalletProvider.apple;
    final enabled = onPressed != null;

    final shape = isApple
        ? RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(WmRadius.card),
            side: isDark ? const BorderSide(color: _white) : BorderSide.none,
          )
        : StadiumBorder(
            side: isDark ? const BorderSide(color: _white) : BorderSide.none,
          );

    return Semantics(
      button: true,
      enabled: enabled,
      label: provider.label,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: WmSizes.buttonHeight),
          child: Material(
            color: _black,
            shape: shape,
            child: InkWell(
              customBorder: shape,
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: WmSpacing.xl,
                  vertical: WmSpacing.md,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: _white,
                      size: WmSizes.icon,
                    ),
                    const SizedBox(width: WmSpacing.sm),
                    Flexible(
                      child: Text(
                        provider.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: isApple ? '.SF Pro Text' : 'Roboto',
                          fontSize: 16,
                          height: 20 / 16,
                          fontWeight: FontWeight.w600,
                          color: _white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

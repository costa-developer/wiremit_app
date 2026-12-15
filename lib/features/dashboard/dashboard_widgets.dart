import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/formatting/date_formatter.dart';
import '../../domain/models.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: WmTypography.heading.copyWith(color: c.textPrimary),
            ),
          ),
        ),
        if (actionLabel != null)
          WmButton(
            label: actionLabel!,
            onPressed: onAction,
            variant: WmButtonVariant.text,
            expand: false,
          ),
      ],
    );
  }
}

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key, required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Row(
      children: [
        WmInitialsAvatar(
          name: customer.fullName,
          size: 48,
          image: const AssetImage('assets/images/tendai.jpg'),
        ),
        const SizedBox(width: WmSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greetingFor(DateTime.now()),
                style: WmTypography.caption.copyWith(color: c.textSecondary),
              ),
              Text(
                customer.firstName,
                style: WmTypography.heading.copyWith(color: c.textPrimary),
              ),
            ],
          ),
        ),
        const SizedBox(width: WmSpacing.md),
        IconButton(
          tooltip: 'Notifications',
          iconSize: WmSizes.icon,
          color: c.textPrimary,
          icon: const Icon(Icons.notifications_none_rounded),
          onPressed: () {
            // TODO: open the notifications screen once it exists.
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No new notifications')),
            );
          },
        ),
      ],
    );
  }
}

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.balance,
    required this.hidden,
    required this.onToggleHidden,
  });

  final Balance balance;
  final bool hidden;
  final VoidCallback onToggleHidden;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Total balance',
              style: WmTypography.body.copyWith(color: c.textSecondary),
            ),
            const SizedBox(width: WmSpacing.xs),
            InkWell(
              onTap: onToggleHidden,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  hidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 18,
                  color: c.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: WmSpacing.xs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: WmAmountDisplay(
            minorUnits: balance.minorUnits,
            currency: balance.currency,
            hidden: hidden,
          ),
        ),
      ],
    );
  }
}

class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key});

  @override
  Widget build(BuildContext context) {
    void soon(String name) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$name is coming soon')));
    }

    return Row(
      children: [
        _QuickAction(
          icon: Icons.north_east_rounded,
          label: 'Send',
          onTap: () => soon('Send'),
        ),
        _QuickAction(
          icon: Icons.add_rounded,
          label: 'Add money',
          onTap: () => soon('Add money'),
        ),
        _QuickAction(
          icon: Icons.south_west_rounded,
          label: 'Request',
          onTap: () => soon('Request'),
        ),
        _QuickAction(
          icon: Icons.more_horiz_rounded,
          label: 'More',
          onTap: () => soon('More'),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Color.alphaBlend(
                      c.primary.withValues(alpha: 0.10),
                      c.surface,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, size: 22, color: c.primary),
                ),
                const SizedBox(height: WmSpacing.xs),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: WmTypography.caption.copyWith(color: c.textPrimary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class IdentityBanner extends StatelessWidget {
  const IdentityBanner({
    super.key,
    required this.status,
    required this.onStart,
  });

  final IdentityStatus status;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case IdentityStatus.verified:
        return const Align(
          alignment: Alignment.centerLeft,
          child: WmStatusChip(
            status: WmStatus.active,
            label: 'Identity verified',
          ),
        );
      case IdentityStatus.inReview:
        return const _Banner(
          title: 'Identity in review',
          message: 'We are checking your documents. This usually takes a few minutes.',
          trailing: WmStatusChip(status: WmStatus.pending, label: 'In review'),
        );
      case IdentityStatus.notStarted:
        return _Banner(
          title: 'Verify your identity',
          message: 'Unlock your card. It takes about 2 minutes.',
          trailing: WmButton(label: 'Start', onPressed: onStart, expand: false),
        );
    }
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.title,
    required this.message,
    required this.trailing,
  });

  final String title;
  final String message;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    // At large text sizes the button moves below the text instead of
    // squeezing it.
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final background = const Color(0xFFDDEEE6);

    final icon = Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
      child: Icon(Icons.verified_user_outlined, size: 18, color: c.primary),
    );

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: WmTypography.body.copyWith(
            fontSize: 14,
            color: c.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          message,
          style: WmTypography.caption.copyWith(
            fontSize: 12,
            color: c.textSecondary,
          ),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFC5DDD2), width: 0.8),
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    icon,
                    const SizedBox(width: WmSpacing.md),
                    Expanded(child: text),
                  ],
                ),
                const SizedBox(height: WmSpacing.md),
                trailing,
              ],
            )
          : Row(
              children: [
                icon,
                const SizedBox(width: WmSpacing.md),
                Expanded(child: text),
                const SizedBox(width: WmSpacing.md),
                trailing,
              ],
            ),
    );
  }
}

class YourCardSection extends StatefulWidget {
  const YourCardSection({
    super.key,
    required this.cards,
    required this.onManage,
  });

  final List<WiremitCard> cards;
  final VoidCallback onManage;

  @override
  State<YourCardSection> createState() => _YourCardSectionState();
}

class _YourCardSectionState extends State<YourCardSection> {
  final _controller = PageController(viewportFraction: 0.88);
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final cards = widget.cards;
    final index = _index.clamp(0, cards.length - 1);
    final card = cards[index];
    final chip = switch (card.walletStatus) {
      WalletStatus.notAdded => const WmStatusChip(
        status: WmStatus.cancelled,
        label: 'Not in wallet',
      ),
      WalletStatus.appleWallet => const WmStatusChip(
        status: WmStatus.active,
        label: 'In Apple Wallet',
      ),
      WalletStatus.googleWallet => const WmStatusChip(
        status: WmStatus.active,
        label: 'In Google Wallet',
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Your card',
          actionLabel: 'Manage',
          onAction: widget.onManage,
        ),
        const SizedBox(height: WmSpacing.sm),
        LayoutBuilder(
          builder: (context, box) {
            final height = (box.maxWidth * 0.88 - WmSpacing.sm) / 1.586;
            return SizedBox(
              height: height,
              child: PageView.builder(
                controller: _controller,
                itemCount: cards.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final item = cards[i];
                  return Padding(
                    padding: EdgeInsets.only(right: WmSpacing.sm),
                    child: WmCardTile(
                      last4: item.last4,
                      holderName: item.holderName,
                      expiry: item.expiryLabel,
                    ),
                  );
                },
              ),
            );
          },
        ),
        if (cards.length > 1) ...[
          const SizedBox(height: WmSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < cards.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == index ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == index ? c.primary : c.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: WmSpacing.md),
        Row(
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: WmSizes.icon,
              color: c.textSecondary,
            ),
            const SizedBox(width: WmSpacing.sm),
            Expanded(
              child: Text(
                'Digital wallet',
                style: WmTypography.body.copyWith(color: c.textSecondary),
              ),
            ),
            chip,
          ],
        ),
      ],
    );
  }
}

class RecentActivitySection extends StatelessWidget {
  const RecentActivitySection({
    super.key,
    required this.activity,
    required this.onSeeAll,
    required this.onRetry,
  });

  final AsyncValue<List<ActivityItem>> activity;
  final VoidCallback onSeeAll;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Recent activity',
          actionLabel: 'See all',
          onAction: onSeeAll,
        ),
        activity.when(
          loading: () => const ActivitySkeleton(),
          error: (_, _) => _InlineError(onRetry: onRetry),
          data: (items) => items.isEmpty
              ? const _EmptyActivity()
              : Column(
                  children: [
                    for (var i = 0; i < items.take(5).length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          thickness: 0.6,
                          indent: 56,
                          color: context.wm.border,
                        ),
                      ActivityRow(item: items[i]),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class ActivityRow extends StatelessWidget {
  const ActivityRow({super.key, required this.item});

  final ActivityItem item;

  WmStatus get _status => switch (item.status) {
    ActivityStatus.pending => WmStatus.pending,
    ActivityStatus.paid => WmStatus.paid,
    ActivityStatus.failed => WmStatus.failed,
    ActivityStatus.cancelled => WmStatus.cancelled,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final when = formatActivityTime(item.createdAt, now: DateTime.now());
    final money = MoneyFormatter.format(
      item.minorUnits,
      currency: item.currency,
    );
    final incoming = item.direction == ActivityDirection.incoming;
    final shown = incoming ? '+$money' : '-$money';
    final showChip = item.status != ActivityStatus.paid;

    return WmListRow(
      leading: ActivityLeading(item: item),
      title: item.counterparty,
      subtitle: when,
      semanticLabel:
          '${item.counterparty}, ${incoming ? 'received' : 'sent'} '
          '$money, ${item.status.name}, $when',
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            shown,
            style: WmTypography.body.copyWith(
              color: incoming ? const Color(0xFF2E7D5B) : c.textPrimary,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (showChip) ...[
            const SizedBox(height: WmSpacing.xs),
            WmStatusChip(status: _status),
          ],
        ],
      ),
    );
  }
}

class _EmptyActivity extends StatelessWidget {
  const _EmptyActivity();

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WmSpacing.xl),
      child: Center(
        child: Text(
          'No activity yet. Your payments will show up here.',
          textAlign: TextAlign.center,
          style: WmTypography.body.copyWith(color: c.textSecondary),
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WmSpacing.lg),
      child: Column(
        children: [
          Text(
            'We could not load your activity.',
            textAlign: TextAlign.center,
            style: WmTypography.body.copyWith(color: c.textSecondary),
          ),
          WmButton(
            label: 'Try again',
            onPressed: onRetry,
            variant: WmButtonVariant.text,
            expand: false,
          ),
        ],
      ),
    );
  }
}

class ActivitySkeleton extends StatelessWidget {
  const ActivitySkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Loading recent activity',
      child: Column(
        children: [
          for (var i = 0; i < 3; i++)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: WmSpacing.sm),
              child: Row(
                children: [
                  WmSkeleton(circle: true, height: 44),
                  SizedBox(width: WmSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WmSkeleton(width: 120, height: 14),
                        SizedBox(height: WmSpacing.sm),
                        WmSkeleton(width: 80, height: 12),
                      ],
                    ),
                  ),
                  WmSkeleton(width: 72, height: 20),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Whole-screen skeleton shown while the dashboard loads.
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Loading your dashboard',
      liveRegion: true,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              WmSkeleton(circle: true, height: 48),
              SizedBox(width: WmSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WmSkeleton(width: 100, height: 12),
                  SizedBox(height: WmSpacing.sm),
                  WmSkeleton(width: 70, height: 16),
                ],
              ),
            ],
          ),
          SizedBox(height: WmSpacing.xl),
          WmSkeleton(height: 132, radius: WmRadius.card),
          SizedBox(height: WmSpacing.lg),
          WmSkeleton(height: 72, radius: WmRadius.card),
          SizedBox(height: WmSpacing.xl),
          WmSkeleton(width: 110, height: 18),
          SizedBox(height: WmSpacing.md),
          WmSkeleton(width: 156, height: 98, radius: WmRadius.card),
          SizedBox(height: WmSpacing.xl),
          WmSkeleton(width: 150, height: 18),
          SizedBox(height: WmSpacing.sm),
          ActivitySkeleton(),
        ],
      ),
    );
  }
}

/// Full-screen error with a retry button.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(WmSpacing.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 48, color: c.textSecondary),
            const SizedBox(height: WmSpacing.lg),
            Text(
              'Something went wrong',
              textAlign: TextAlign.center,
              style: WmTypography.title.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: WmSpacing.sm),
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: WmTypography.body.copyWith(color: c.textSecondary),
              ),
            ),
            const SizedBox(height: WmSpacing.xl),
            WmButton(label: 'Try again', onPressed: onRetry, expand: false),
          ],
        ),
      ),
    );
  }
}

/// Leading visual for an activity row: a category icon for known merchants,
/// initials for people and anything we cannot classify.
class ActivityLeading extends StatelessWidget {
  const ActivityLeading({super.key, required this.item});

  final ActivityItem item;

  static IconData? _merchantIcon(String name) {
    final n = name.toLowerCase();
    bool has(List<String> keys) => keys.any(n.contains);

    if (has(['starbucks', 'coffee', 'cafe', 'café', 'espresso', 'bakery'])) {
      return Icons.local_cafe_outlined;
    }
    if (has([
      'restaurant',
      'kfc',
      'nando',
      'mcdonald',
      'burger',
      'pizza',
      'steers',
      'wimpy',
      'uber eats',
      'mr d',
    ])) {
      return Icons.restaurant_outlined;
    }
    if (has([
      'woolworths',
      'checkers',
      'pick n pay',
      'spar',
      'shoprite',
      'supermarket',
      'grocer',
      'food lover',
    ])) {
      return Icons.shopping_basket_outlined;
    }
    if (has(['engen', 'shell', 'bp ', 'sasol', 'total', 'petrol', 'fuel'])) {
      return Icons.local_gas_station_outlined;
    }
    if (has(['uber', 'bolt', 'taxi', 'gautrain', 'parking'])) {
      return Icons.directions_car_outlined;
    }
    if (has([
      'netflix',
      'showmax',
      'spotify',
      'dstv',
      'cinema',
      'ster-kinekor',
    ])) {
      return Icons.movie_outlined;
    }
    if (has(['vodacom', 'mtn', 'telkom', 'cell c', 'airtime', 'data'])) {
      return Icons.phone_android_outlined;
    }
    if (has(['eskom', 'electricity', 'water', 'municipal', 'prepaid'])) {
      return Icons.bolt_outlined;
    }
    if (has([
      'pharmacy',
      'clicks',
      'dis-chem',
      'dischem',
      'doctor',
      'clinic',
    ])) {
      return Icons.local_pharmacy_outlined;
    }
    if (has([
      'amazon',
      'takealot',
      'mr price',
      'zara',
      'h&m',
      'shop',
      'store',
    ])) {
      return Icons.shopping_bag_outlined;
    }
    if (has([
      'airline',
      'flysafair',
      'airways',
      'hotel',
      'airbnb',
      'booking',
    ])) {
      return Icons.flight_outlined;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final icon = _merchantIcon(item.counterparty) ?? Icons.person_rounded;
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          c.textSecondary.withValues(alpha: 0.10),
          c.surface,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 22, color: c.textSecondary),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/settings/settings_providers.dart';
import '../../domain/repositories.dart';
import 'dashboard_providers.dart';
import 'dashboard_widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({
    super.key,
    required this.onStartVerification,
    required this.onManageCard,
    required this.onSeeAllActivity,
  });

  final VoidCallback onStartVerification;
  final VoidCallback onManageCard;
  final VoidCallback onSeeAllActivity;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(activityProvider);
    await ref.read(dashboardProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    final hidden = ref.watch(hideBalanceProvider);

    return Scaffold(
      body: SafeArea(
        child: dashboard.when(
          loading: () => const SingleChildScrollView(
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.all(WmSpacing.screen),
            child: DashboardSkeleton(),
          ),
          error: (error, _) => ErrorView(
            message: error is RepositoryException
                ? error.message
                : 'Something went wrong. Please try again.',
            onRetry: () => ref.read(dashboardProvider.notifier).reload(),
          ),
          data: (data) {
            final activity = ref.watch(activityProvider);
            return RefreshIndicator(
              onRefresh: () => _refresh(ref),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(WmSpacing.screen),
                children: [
                  DashboardHeader(customer: data.customer),
                  const SizedBox(height: WmSpacing.xl),
                  BalanceCard(
                    balance: data.balance,
                    hidden: hidden,
                    onToggleHidden: () =>
                        ref.read(hideBalanceProvider.notifier).toggle(),
                  ),
                  const SizedBox(height: WmSpacing.lg),
                  IdentityBanner(
                    status: data.identityStatus,
                    onStart: onStartVerification,
                  ),
                  const SizedBox(height: WmSpacing.xl),
                  YourCardSection(cards: data.cards, onManage: onManageCard),
                  const SizedBox(height: WmSpacing.xl),
                  RecentActivitySection(
                    activity: activity,
                    onSeeAll: onSeeAllActivity,
                    onRetry: () => ref.invalidate(activityProvider),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

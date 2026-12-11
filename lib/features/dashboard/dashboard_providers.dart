import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../domain/models.dart';

/// Loads the dashboard and keeps it up to date as flows A and B change it.
class DashboardNotifier extends AsyncNotifier<DashboardData> {
  @override
  Future<DashboardData> build() {
    return ref.read(dashboardRepositoryProvider).loadDashboard();
  }

  /// Pull to refresh: old data stays on screen until the new data arrives.
  Future<void> refresh() async {
    final repo = ref.read(dashboardRepositoryProvider);
    state = await AsyncValue.guard(repo.loadDashboard);
  }

  /// Retry from the error screen: shows the loading skeleton again.
  Future<void> reload() async {
    state = const AsyncLoading();
    await refresh();
  }

  /// Flow A: the card was added to a wallet.
  Future<void> setWalletStatus(WalletStatus status) async {
    await ref.read(dashboardRepositoryProvider).setWalletStatus(status);
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(card: current.card.copyWith(walletStatus: status)),
    );
  }

  /// Flow B: identity verification moved forward.
  Future<void> setIdentityStatus(IdentityStatus status) async {
    await ref.read(dashboardRepositoryProvider).setIdentityStatus(status);
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(identityStatus: status));
  }
}

final dashboardProvider =
    AsyncNotifierProvider<DashboardNotifier, DashboardData>(
  DashboardNotifier.new,
  // No automatic retries: the error state must be visible and user-driven.
  retry: (count, error) => null,
);

/// The 1,000 activity items.
final activityProvider = FutureProvider<List<ActivityItem>>(
  (ref) => ref.read(dashboardRepositoryProvider).loadActivity(),
  retry: (count, error) => null,
);

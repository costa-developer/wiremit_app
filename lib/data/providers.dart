import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/debug/debug_flags.dart';
import '../domain/repositories.dart';
import '../domain/wallet_service.dart';
import 'mock_dashboard_repository.dart';
import 'mock_wallet_service.dart';

/// The one place that decides which implementations the app uses.
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return MockDashboardRepository(
    shouldFail: () => ref.read(simulateDashboardFailureProvider),
  );
});

final walletServiceProvider = Provider<WalletProvisioningService>((ref) {
  return MockWalletProvisioningService(
    notEligible: () => ref.read(simulateWalletNotEligibleProvider),
  );
});

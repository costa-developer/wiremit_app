import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/debug/debug_flags.dart';
import '../domain/repositories.dart';
import 'mock_dashboard_repository.dart';

/// The one place that decides which repository the app uses.
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return MockDashboardRepository(
    shouldFail: () => ref.read(simulateDashboardFailureProvider),
  );
});

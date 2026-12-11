import 'models.dart';

/// What the app needs from a data source. Screens and providers depend on
/// this interface only, so the mock can be swapped for a real API later.
abstract interface class DashboardRepository {
  Future<DashboardData> loadDashboard();
  Future<List<ActivityItem>> loadActivity();
  Future<void> setWalletStatus(WalletStatus status);
  Future<void> setIdentityStatus(IdentityStatus status);
}

/// A failure the UI can show to the user. The message is user-safe.
class RepositoryException implements Exception {
  const RepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

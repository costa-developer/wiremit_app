import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../domain/models.dart';
import '../domain/repositories.dart';
import 'dto/activity_dto.dart';
import 'dto/dashboard_dto.dart';

/// Reads bundled JSON after a simulated delay. [shouldFail] is the debug
/// switch: when it returns true every load throws, so the error state
/// can be shown on demand.
class MockDashboardRepository implements DashboardRepository {
  MockDashboardRepository({
    required this.shouldFail,
    this.delay = const Duration(milliseconds: 900),
    AssetBundle? bundle,
  }) : _bundle = bundle ?? rootBundle;

  final bool Function() shouldFail;
  final Duration delay;
  final AssetBundle _bundle;

  // Local state that flows A and B change. Lives for the app session.
  WalletStatus _walletStatus = WalletStatus.notAdded;
  IdentityStatus? _identityOverride;

  Future<void> _simulateNetwork() async {
    await Future<void>.delayed(delay);
    if (shouldFail()) {
      throw const RepositoryException(
        'We could not load your data. Check your connection and try again.',
      );
    }
  }

  @override
  Future<DashboardData> loadDashboard() async {
    await _simulateNetwork();
    final raw = await _bundle.loadString('assets/data/dashboard.json');
    final dto = DashboardDto.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    final data = dto.toDomain();
    return data.copyWith(
      card: data.card.copyWith(walletStatus: _walletStatus),
      identityStatus: _identityOverride ?? data.identityStatus,
    );
  }

  @override
  Future<List<ActivityItem>> loadActivity() async {
    await _simulateNetwork();
    final raw = await _bundle.loadString('assets/data/activity.json');
    final list = jsonDecode(raw) as List<dynamic>;
    return [
      for (final json in list)
        ActivityDto.fromJson(json as Map<String, dynamic>).toDomain(),
    ];
  }

  @override
  Future<void> setWalletStatus(WalletStatus status) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _walletStatus = status;
  }

  @override
  Future<void> setIdentityStatus(IdentityStatus status) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _identityOverride = status;
  }
}

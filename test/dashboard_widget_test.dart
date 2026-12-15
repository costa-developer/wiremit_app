import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiremit_app/core/settings/settings_providers.dart';
import 'package:wiremit_app/data/providers.dart';
import 'package:wiremit_app/domain/models.dart';
import 'package:wiremit_app/domain/repositories.dart';
import 'package:wiremit_app/features/shell/main_shell.dart';
import 'package:wm_ui/wm_ui.dart';

/// A repository with no delay. It fails the first [failures] loads.
class FakeRepository implements DashboardRepository {
  FakeRepository({this.failures = 0});

  int failures;

  @override
  Future<DashboardData> loadDashboard() async {
    if (failures > 0) {
      failures--;
      throw const RepositoryException('We could not load your data.');
    }
    return DashboardData(
      customer: const Customer(
        id: 'c1',
        firstName: 'Rudo',
        lastName: 'Moyo',
        phoneMasked: '+263 77 ••• 4567',
      ),
      balance: Balance(
        minorUnits: 124050,
        currency: 'USD',
        updatedAt: DateTime(2026, 12, 11),
      ),
      card: const WiremitCard(
        id: 'k1',
        brand: 'Visa',
        last4: '4417',
        expiryMonth: 8,
        expiryYear: 29,
        holderName: 'Rudo Moyo',
        status: CardStatus.active,
      ),
      identityStatus: IdentityStatus.notStarted,
    );
  }

  @override
  Future<List<ActivityItem>> loadActivity() async => const [];

  @override
  Future<void> setWalletStatus(WalletStatus status) async {}

  @override
  Future<void> setIdentityStatus(IdentityStatus status) async {}
}

Future<void> _pumpApp(WidgetTester tester, FakeRepository repository) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        dashboardRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(
        theme: WmTheme.light,
        darkTheme: WmTheme.dark,
        home: const MainShell(),
      ),
    ),
  );
}

/// Lets the async loads finish. pumpAndSettle would never return while the
/// skeleton's loading animation is still running.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('dashboard shows the balance once it has loaded', (tester) async {
    await _pumpApp(tester, FakeRepository());
    await _settle(tester);

    expect(find.text('USD 1,240.50'), findsOneWidget);
    expect(find.text('Something went wrong'), findsNothing);
  });

  testWidgets('error state shows a message and retry recovers', (tester) async {
    await _pumpApp(tester, FakeRepository(failures: 1));
    await _settle(tester);

    // Error state: message and retry button, no balance.
    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('We could not load your data.'), findsOneWidget);
    expect(find.text('USD 1,240.50'), findsNothing);

    // Retry: the second load succeeds.
    await tester.tap(find.text('Try again'));
    await _settle(tester);

    expect(find.text('Something went wrong'), findsNothing);
    expect(find.text('USD 1,240.50'), findsOneWidget);
  });
}

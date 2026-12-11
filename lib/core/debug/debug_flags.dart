import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A simple on/off switch for debugging. Not saved between launches.
class DebugFlag extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

/// Makes the dashboard repository fail, to show loading and error states.
final simulateDashboardFailureProvider =
    NotifierProvider<DebugFlag, bool>(DebugFlag.new);

/// Makes the next liveness check fail, to show the Liveness failed screen.
final simulateLivenessFailureProvider =
    NotifierProvider<DebugFlag, bool>(DebugFlag.new);

/// Makes adding the card to a wallet fail with "card not eligible".
final simulateWalletNotEligibleProvider =
    NotifierProvider<DebugFlag, bool>(DebugFlag.new);

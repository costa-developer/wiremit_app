import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/device_auth_service.dart';

/// Sample card details for the mock. Never logged, never persisted.
class CardSecrets {
  const CardSecrets({required this.number, required this.cvv});

  final String number;
  final String cvv;
}

final cardSecretsProvider = Provider<CardSecrets>(
  (ref) => const CardSecrets(number: '4000 0012 3456 4417', cvv: '123'),
);

/// Whether the card details are visible, and for how many more seconds.
class CardReveal {
  const CardReveal({this.secondsLeft = 0});

  final int secondsLeft;
  bool get visible => secondsLeft > 0;
}

class CardRevealNotifier extends Notifier<CardReveal> {
  static const visibleSeconds = 30;
  Timer? _timer;

  @override
  CardReveal build() {
    ref.onDispose(() => _timer?.cancel());
    return const CardReveal();
  }

  /// Asks the device to confirm the user, then shows the details for 30 s.
  Future<AuthResult> reveal() async {
    final result = await ref
        .read(deviceAuthServiceProvider)
        .authenticate(reason: 'Confirm it is you to show your card details');
    if (!ref.mounted || result != AuthResult.success) return result;

    _timer?.cancel();
    state = const CardReveal(secondsLeft: visibleSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final left = state.secondsLeft - 1;
      if (left <= 0) {
        hide();
      } else {
        state = CardReveal(secondsLeft: left);
      }
    });
    return result;
  }

  void hide() {
    _timer?.cancel();
    _timer = null;
    state = const CardReveal();
  }
}

/// Auto-disposes, so leaving the screen always hides the details.
final cardRevealProvider =
    NotifierProvider.autoDispose<CardRevealNotifier, CardReveal>(
  CardRevealNotifier.new,
);

/// Freeze and payment switches. Local to the mock, kept for the session.
class CardControls {
  const CardControls({
    this.frozen = false,
    this.contactless = true,
    this.online = true,
  });

  final bool frozen;
  final bool contactless;
  final bool online;

  CardControls copyWith({bool? frozen, bool? contactless, bool? online}) {
    return CardControls(
      frozen: frozen ?? this.frozen,
      contactless: contactless ?? this.contactless,
      online: online ?? this.online,
    );
  }
}

class CardControlsNotifier extends Notifier<CardControls> {
  @override
  CardControls build() => const CardControls();

  void setFrozen(bool value) => state = state.copyWith(frozen: value);
  void setContactless(bool value) => state = state.copyWith(contactless: value);
  void setOnline(bool value) => state = state.copyWith(online: value);
}

final cardControlsProvider =
    NotifierProvider<CardControlsNotifier, CardControls>(
  CardControlsNotifier.new,
);

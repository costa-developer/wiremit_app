import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/validation/validators.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../domain/wallet_service.dart';
import '../dashboard/dashboard_providers.dart';

enum WalletStep { confirm, adding, added, failed }

enum WalletFailure { tooManyAttempts, notEligible }

class WalletFlowState {
  const WalletFlowState({
    this.step = WalletStep.confirm,
    this.attemptsLeft = 3,
    this.resendSeconds = 30,
    this.termsAccepted = false,
    this.errorText,
    this.failure,
  });

  final WalletStep step;
  final int attemptsLeft;
  final int resendSeconds;
  final bool termsAccepted;
  final String? errorText;
  final WalletFailure? failure;

  WalletFlowState copyWith({
    WalletStep? step,
    int? attemptsLeft,
    int? resendSeconds,
    bool? termsAccepted,
    String? errorText,
    bool clearError = false,
    WalletFailure? failure,
  }) {
    return WalletFlowState(
      step: step ?? this.step,
      attemptsLeft: attemptsLeft ?? this.attemptsLeft,
      resendSeconds: resendSeconds ?? this.resendSeconds,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      errorText: clearError ? null : (errorText ?? this.errorText),
      failure: failure ?? this.failure,
    );
  }
}

class WalletFlowNotifier extends Notifier<WalletFlowState> {
  static const maxAttempts = 3;
  static const resendDelay = 30;

  Timer? _timer;

  @override
  WalletFlowState build() {
    ref.onDispose(() => _timer?.cancel());
    _startTimer();
    return const WalletFlowState();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final left = state.resendSeconds - 1;
      if (left <= 0) {
        _timer?.cancel();
        state = state.copyWith(resendSeconds: 0);
      } else {
        state = state.copyWith(resendSeconds: left);
      }
    });
  }

  void resend() {
    if (state.resendSeconds > 0) return;
    state = state.copyWith(resendSeconds: resendDelay, clearError: true);
    _startTimer();
  }

  void setTerms(bool value) => state = state.copyWith(termsAccepted: value);

  void clearError() => state = state.copyWith(clearError: true);

  Future<void> submit(String code) async {
    if (state.step != WalletStep.confirm) return;

    final invalid = Validators.otp(code);
    if (invalid != null) {
      state = state.copyWith(errorText: invalid);
      return;
    }
    if (!state.termsAccepted) {
      state = state.copyWith(
        errorText: 'Please agree to the card terms to continue.',
      );
      return;
    }

    state = state.copyWith(step: WalletStep.adding, clearError: true);
    final service = ref.read(walletServiceProvider);

    final accepted = await service.verifyCode(code);
    if (!ref.mounted) return;

    if (!accepted) {
      final left = state.attemptsLeft - 1;
      if (left <= 0) {
        state = state.copyWith(
          step: WalletStep.failed,
          attemptsLeft: 0,
          failure: WalletFailure.tooManyAttempts,
        );
        return;
      }
      state = state.copyWith(
        step: WalletStep.confirm,
        attemptsLeft: left,
        errorText: 'That code is not right. '
            '$left ${left == 1 ? 'attempt' : 'attempts'} left.',
      );
      return;
    }

    try {
      await service.provision();
      if (!ref.mounted) return;
      final target = defaultTargetPlatform == TargetPlatform.iOS
          ? WalletStatus.appleWallet
          : WalletStatus.googleWallet;
      await ref.read(dashboardProvider.notifier).setWalletStatus(target);
      if (!ref.mounted) return;
      state = state.copyWith(step: WalletStep.added);
    } on WalletNotEligibleException {
      if (!ref.mounted) return;
      state = state.copyWith(
        step: WalletStep.failed,
        failure: WalletFailure.notEligible,
      );
    }
  }
}

/// Auto-disposes, so every visit to the flow starts fresh.
final walletFlowProvider =
    NotifierProvider.autoDispose<WalletFlowNotifier, WalletFlowState>(
  WalletFlowNotifier.new,
);

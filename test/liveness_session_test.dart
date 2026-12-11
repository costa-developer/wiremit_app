import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/features/identity/liveness_session.dart';

/// Runs the session in 100 ms steps until it ends or [limit] is reached.
void run(
  LivenessSession session, {
  bool poseHeld = true,
  Duration limit = const Duration(seconds: 120),
}) {
  const step = Duration(milliseconds: 100);
  var elapsed = Duration.zero;
  while (session.isRunning && elapsed < limit) {
    session.tick(step, poseHeld: poseHeld);
    elapsed += step;
  }
}

void main() {
  const checks = [
    LivenessCheck.lookStraight,
    LivenessCheck.blink,
    LivenessCheck.turnLeft,
    LivenessCheck.smile,
  ];

  group('LivenessSession', () {
    test('passes when every pose is held', () {
      final session = LivenessSession(checks: checks);
      run(session);
      expect(session.status, LivenessStatus.passed);
      expect(session.completed, checks);
      expect(session.overallProgress, 1);
      expect(session.current, isNull);
    });

    test('asks for the checks in order and tracks progress', () {
      final session = LivenessSession(checks: checks);
      expect(session.current, LivenessCheck.lookStraight);

      session.tick(const Duration(milliseconds: 750));
      expect(session.checkProgress, closeTo(0.5, 0.001));

      session.tick(const Duration(milliseconds: 750));
      expect(session.current, LivenessCheck.blink);
      expect(session.completed, [LivenessCheck.lookStraight]);
      expect(session.overallProgress, closeTo(0.25, 0.001));
    });

    test('times out when the pose is never held', () {
      final session = LivenessSession(checks: checks);
      run(session, poseHeld: false);
      expect(session.status, LivenessStatus.timedOut);
      expect(session.failedCheck, LivenessCheck.lookStraight);
    });

    test('losing the pose resets the hold', () {
      final session = LivenessSession(checks: checks);
      session.tick(const Duration(milliseconds: 1000));
      expect(session.checkProgress, greaterThan(0));
      session.tick(const Duration(milliseconds: 100), poseHeld: false);
      expect(session.checkProgress, 0);
      expect(session.isRunning, isTrue);
    });

    test('fails on the check chosen by the debug option', () {
      final session =
          LivenessSession(checks: checks, failOn: LivenessCheck.turnLeft);
      run(session);
      expect(session.status, LivenessStatus.failed);
      expect(session.failedCheck, LivenessCheck.turnLeft);
      expect(
        session.completed,
        [LivenessCheck.lookStraight, LivenessCheck.blink],
      );
    });

    test('ignores ticks after the session has ended', () {
      final session = LivenessSession(checks: checks);
      run(session);
      session.tick(const Duration(seconds: 5), poseHeld: false);
      expect(session.status, LivenessStatus.passed);
    });
  });

  group('LivenessCheck.randomOrder', () {
    test('returns four different checks', () {
      final order = LivenessCheck.randomOrder(Random(1));
      expect(order, hasLength(4));
      expect(order.toSet(), hasLength(4));
    });

    test('is repeatable with the same seed and varies with another', () {
      final a = LivenessCheck.randomOrder(Random(7));
      final b = LivenessCheck.randomOrder(Random(7));
      expect(a, b);

      final orders = {
        for (var seed = 0; seed < 20; seed++)
          LivenessCheck.randomOrder(Random(seed)).join(','),
      };
      expect(orders.length, greaterThan(1));
    });
  });
}

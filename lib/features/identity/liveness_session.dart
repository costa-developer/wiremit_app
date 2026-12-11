import 'dart:math';

/// The face checks the customer is guided through.
enum LivenessCheck {
  lookStraight('Look straight at the camera', 'Look straight'),
  blink('Blink slowly', 'Blink'),
  turnLeft('Turn your head slowly to the left', 'Turn left'),
  turnRight('Turn your head slowly to the right', 'Turn right'),
  smile('Give us a natural smile', 'Smile');

  const LivenessCheck(this.prompt, this.shortLabel);

  /// Spoken and shown as the instruction.
  final String prompt;

  /// Used on the progress chips.
  final String shortLabel;

  /// A random order of [count] different checks. Pass a seeded [Random]
  /// to get a repeatable order in tests.
  static List<LivenessCheck> randomOrder(Random random, {int count = 4}) {
    final all = [...LivenessCheck.values]..shuffle(random);
    return all.take(count).toList();
  }
}

enum LivenessStatus { running, passed, failed, timedOut }

/// The state machine behind the liveness check. It knows nothing about the
/// camera: the screen calls [tick] with elapsed time and whether the pose
/// is currently being held. The face detection is mocked, so the screen
/// simply reports the pose as held.
class LivenessSession {
  LivenessSession({
    required this.checks,
    this.holdDuration = const Duration(milliseconds: 1500),
    this.timeout = const Duration(seconds: 10),
    this.failOn,
  }) : assert(checks.isNotEmpty, 'At least one check is needed');

  final List<LivenessCheck> checks;

  /// How long a pose must be held to pass a check.
  final Duration holdDuration;

  /// How long one check may take before the whole session times out.
  final Duration timeout;

  /// Debug option: this check fails when it would otherwise pass.
  final LivenessCheck? failOn;

  int _index = 0;
  Duration _held = Duration.zero;
  Duration _waited = Duration.zero;
  LivenessStatus _status = LivenessStatus.running;
  LivenessCheck? _failedCheck;

  LivenessStatus get status => _status;
  bool get isRunning => _status == LivenessStatus.running;

  /// The check being asked for now, or null when the session has ended.
  LivenessCheck? get current => isRunning ? checks[_index] : null;

  /// The check that failed or timed out, when the session did not pass.
  LivenessCheck? get failedCheck => _failedCheck;

  List<LivenessCheck> get completed => checks.sublist(0, _index);

  /// 0 to 1 for the check in progress.
  double get checkProgress =>
      (_held.inMilliseconds / holdDuration.inMilliseconds).clamp(0.0, 1.0);

  /// 0 to 1 for the whole session.
  double get overallProgress => _status == LivenessStatus.passed
      ? 1
      : (_index + (isRunning ? checkProgress : 0)) / checks.length;

  /// Moves time forward by [elapsed]. [poseHeld] says whether the customer
  /// is holding the requested pose right now.
  void tick(Duration elapsed, {bool poseHeld = true}) {
    if (!isRunning) return;

    _waited += elapsed;
    _held = poseHeld ? _held + elapsed : Duration.zero;

    if (_held >= holdDuration) {
      if (checks[_index] == failOn) {
        _failedCheck = checks[_index];
        _status = LivenessStatus.failed;
        return;
      }
      _index++;
      _held = Duration.zero;
      _waited = Duration.zero;
      if (_index >= checks.length) _status = LivenessStatus.passed;
      return;
    }

    if (_waited >= timeout) {
      _failedCheck = checks[_index];
      _status = LivenessStatus.timedOut;
    }
  }
}

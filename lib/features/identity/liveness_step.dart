import 'dart:async';
import 'dart:math';

import 'package:camera/camera.dart' show CameraLensDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/debug/debug_flags.dart';
import 'camera_session.dart';
import 'identity_flow.dart';
import 'identity_widgets.dart';
import 'liveness_session.dart';

class LivenessStep extends ConsumerStatefulWidget {
  const LivenessStep({
    super.key,
    required this.onPassed,
    required this.onFailed,
  });

  final VoidCallback onPassed;
  final void Function(LivenessStatus status, LivenessCheck? check) onFailed;

  @override
  ConsumerState<LivenessStep> createState() => _LivenessStepState();
}

class _LivenessStepState extends ConsumerState<LivenessStep>
    with WidgetsBindingObserver {
  static const _tick = Duration(milliseconds: 100);

  final CameraSession _camera = CameraSession(lens: CameraLensDirection.front);
  LivenessSession? _session;
  Timer? _timer;
  bool _appActive = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _camera.init();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _camera.dispose();
    super.dispose();
  }

  // The pose counts as held only while the app is in front, so leaving the
  // app mid-check ends in a timeout instead of a silent pass.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appActive = state == AppLifecycleState.resumed;
    if (_appActive) _camera.recheck();
  }

  bool get _canStart =>
      _session == null &&
      (_camera.isReady || _camera.state == CameraAccessState.unavailable);

  void _start() {
    final order = LivenessCheck.randomOrder(Random());
    final fail = ref.read(simulateLivenessFailureProvider);
    setState(() {
      _session = LivenessSession(
        checks: order,
        failOn: fail ? order[1] : null,
      );
    });
    _timer = Timer.periodic(_tick, (_) => _onTick());
  }

  void _onTick() {
    final session = _session;
    if (session == null || !mounted) return;
    final before = session.completed.length;
    session.tick(_tick, poseHeld: _appActive);
    if (session.completed.length > before && session.isRunning) {
      HapticFeedback.lightImpact();
    }
    setState(() {});
    if (!session.isRunning) {
      _timer?.cancel();
      _finish(session);
    }
  }

  Future<void> _finish(LivenessSession session) async {
    if (session.status == LivenessStatus.passed) {
      HapticFeedback.mediumImpact();
      final bytes = _camera.isReady ? await _camera.capture() : null;
      if (!mounted) return;
      await ref
          .read(identityFlowProvider.notifier)
          .saveSelfie(bytes ?? simulatedImageBytes);
      if (!mounted) return;
      widget.onPassed();
    } else {
      HapticFeedback.heavyImpact();
      widget.onFailed(session.status, session.failedCheck);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return ListenableBuilder(
      listenable: _camera,
      builder: (context, _) {
        final session = _session;
        final unavailable = _camera.state == CameraAccessState.unavailable;
        final current = session?.current;
        final prompt = session == null
            ? 'Get ready'
            : (current?.prompt ?? 'Checking your selfie');
        final hint = session == null
            ? 'Hold your phone at eye level, then tap Start.'
            : 'Good light, no glasses or hat';

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(WmSpacing.screen),
                children: [
                  const WmStepIndicator(
                    current: 2,
                    total: 3,
                    label: 'Liveness',
                  ),
                  const SizedBox(height: WmSpacing.lg),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: WmCameraFrame(
                        shape: WmFrameShape.face,
                        progress: session?.overallProgress ?? 0,
                        placeholder: unavailable
                            ? 'Simulated camera preview'
                            : 'Front camera',
                        semanticLabel:
                            'Front camera preview with a face outline',
                        child: _camera.isReady
                            ? CameraPreviewFill(
                                controller: _camera.controller!,
                              )
                            : null,
                      ),
                    ),
                  ),
                  CameraAccessPanel(
                    session: _camera,
                    purpose: 'check that it is really you',
                  ),
                  const SizedBox(height: WmSpacing.lg),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      prompt,
                      textAlign: TextAlign.center,
                      style: WmTypography.title.copyWith(color: c.textPrimary),
                    ),
                  ),
                  const SizedBox(height: WmSpacing.xs),
                  Text(
                    hint,
                    textAlign: TextAlign.center,
                    style:
                        WmTypography.caption.copyWith(color: c.textSecondary),
                  ),
                  if (session != null && session.isRunning) ...[
                    const SizedBox(height: WmSpacing.xs),
                    Text(
                      'Check ${session.completed.length + 1} of '
                      '${session.checks.length}',
                      textAlign: TextAlign.center,
                      style: WmTypography.caption
                          .copyWith(color: c.textSecondary),
                    ),
                  ],
                  if (session != null) ...[
                    const SizedBox(height: WmSpacing.lg),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: WmSpacing.sm,
                      runSpacing: WmSpacing.sm,
                      children: [
                        for (final check in session.checks)
                          _CheckChip(
                            label: check.shortLabel,
                            state: session.completed.contains(check)
                                ? _ChipState.done
                                : (check == current
                                    ? _ChipState.current
                                    : _ChipState.waiting),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (session == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  WmSpacing.screen,
                  WmSpacing.sm,
                  WmSpacing.screen,
                  WmSpacing.sm,
                ),
                child: WmButton(
                  label: 'Start check',
                  onPressed: _canStart ? _start : null,
                ),
              ),
          ],
        );
      },
    );
  }
}

enum _ChipState { waiting, current, done }

class _CheckChip extends StatelessWidget {
  const _CheckChip({required this.label, required this.state});

  final String label;
  final _ChipState state;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final done = state == _ChipState.done;
    final current = state == _ChipState.current;
    final spoken = switch (state) {
      _ChipState.done => 'done',
      _ChipState.current => 'current',
      _ChipState.waiting => 'waiting',
    };

    return Semantics(
      label: '$label, $spoken',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: WmMotion.of(context),
        padding: const EdgeInsets.symmetric(
          horizontal: WmSpacing.md,
          vertical: WmSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: done ? c.successContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(WmRadius.pill),
          border: Border.all(
            color: current ? c.primary : (done ? c.success : c.border),
            width: current ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (done) ...[
              Icon(Icons.check, size: 16, color: c.success),
              const SizedBox(width: WmSpacing.xs),
            ],
            Text(
              label,
              style: WmTypography.caption.copyWith(
                color: done ? c.success : c.textPrimary,
                fontWeight: current ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

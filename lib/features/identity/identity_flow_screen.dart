import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import 'document_step.dart';
import 'identity_flow.dart';
import 'identity_widgets.dart';
import 'liveness_session.dart';
import 'liveness_step.dart';
import 'review_step.dart';

enum _Step { document, liveness, failed, review, submitted }

/// Flow B. Holds the current step; the images and answers live in
/// [identityFlowProvider], which is cleared when this screen closes.
class IdentityFlowScreen extends ConsumerStatefulWidget {
  const IdentityFlowScreen({super.key});

  @override
  ConsumerState<IdentityFlowScreen> createState() =>
      _IdentityFlowScreenState();
}

class _IdentityFlowScreenState extends ConsumerState<IdentityFlowScreen> {
  _Step _step = _Step.document;
  LivenessStatus _failStatus = LivenessStatus.failed;
  LivenessCheck? _failCheck;

  void _go(_Step step) => setState(() => _step = step);

  void _back() {
    if (_step == _Step.document) {
      Navigator.of(context).pop();
    } else {
      _go(_Step.document);
    }
  }

  void _close() => Navigator.of(context).popUntil((r) => r.isFirst);

  String get _title => switch (_step) {
        _Step.document || _Step.submitted => 'Verify identity',
        _Step.liveness || _Step.failed => 'Selfie check',
        _Step.review => 'Check your photos',
      };

  @override
  Widget build(BuildContext context) {
    // Watching keeps the stored images alive until this screen closes.
    final flow = ref.watch(identityFlowProvider);
    final c = context.wm;

    final Widget body = switch (_step) {
      _Step.document => DocumentStep(
          key: const ValueKey('document'),
          onContinue: () => _go(flow.selfieCaptured ? _Step.review : _Step.liveness),
        ),
      _Step.liveness => LivenessStep(
          key: const ValueKey('liveness'),
          onPassed: () => _go(_Step.review),
          onFailed: (status, check) => setState(() {
            _failStatus = status;
            _failCheck = check;
            _step = _Step.failed;
          }),
        ),
      _Step.failed => _LivenessFailedView(
          key: const ValueKey('failed'),
          status: _failStatus,
          check: _failCheck,
          onTryAgain: () => _go(_Step.liveness),
          onCancel: _back,
        ),
      _Step.review => ReviewStep(
          key: const ValueKey('review'),
          onRetakeDocument: () async {
            await ref.read(identityFlowProvider.notifier).clearDocument();
            _go(_Step.document);
          },
          onRetakeSelfie: () async {
            await ref.read(identityFlowProvider.notifier).clearSelfie();
            _go(_Step.liveness);
          },
          onSubmitted: () => _go(_Step.submitted),
        ),
      _Step.submitted => ResultView(
          key: const ValueKey('submitted'),
          icon: Icons.check,
          iconColor: c.success,
          iconBackground: c.successContainer,
          title: 'Submitted',
          message: 'We are reviewing your identity. This usually takes a few '
              'minutes, and we will unlock your card when it is done. Your '
              'photos have been deleted from this phone.',
          extra: const WmStatusChip(
            status: WmStatus.pending,
            label: 'In review',
          ),
          actions: [WmButton(label: 'Done', onPressed: _close)],
        ),
    };

    return PopScope(
      canPop: _step == _Step.document || _step == _Step.submitted,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_title),
          automaticallyImplyLeading: false,
          leading: _step == _Step.submitted
              ? null
              : IconButton(
                  tooltip: 'Back',
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _back,
                ),
          actions: [
            if (_step == _Step.liveness)
              IconButton(
                tooltip: 'Close selfie check',
                icon: const Icon(Icons.close),
                onPressed: () => _go(_Step.document),
              ),
          ],
        ),
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: WmMotion.of(context),
            child: body,
          ),
        ),
      ),
    );
  }
}

class _LivenessFailedView extends StatelessWidget {
  const _LivenessFailedView({
    super.key,
    required this.status,
    required this.check,
    required this.onTryAgain,
    required this.onCancel,
  });

  final LivenessStatus status;
  final LivenessCheck? check;
  final VoidCallback onTryAgain;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final timedOut = status == LivenessStatus.timedOut;
    final step = check?.shortLabel.toLowerCase();

    Widget tip(String text) => Padding(
          padding: const EdgeInsets.only(bottom: WmSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.check, size: 18, color: c.primary),
              const SizedBox(width: WmSpacing.sm),
              Expanded(
                child: Text(
                  text,
                  style: WmTypography.body.copyWith(color: c.textPrimary),
                ),
              ),
            ],
          ),
        );

    return ResultView(
      icon: Icons.error_outline,
      iconColor: c.error,
      iconBackground: c.errorContainer,
      title: timedOut ? 'We ran out of time' : 'Liveness check failed',
      message: timedOut
          ? 'We did not see the "$step" step in time. Nothing was submitted.'
          : 'We could not confirm the "$step" step. Nothing was submitted.',
      extra: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          tip('Face a light, not a window or lamp behind you.'),
          tip('Take off glasses, a hat or a mask.'),
          tip('Hold your phone at eye level and keep your face in the oval.'),
          tip('Move slowly and follow each instruction.'),
        ],
      ),
      actions: [
        WmButton(label: 'Try again', onPressed: onTryAgain),
        WmButton(
          label: 'Cancel',
          onPressed: onCancel,
          variant: WmButtonVariant.text,
        ),
      ],
    );
  }
}

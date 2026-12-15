import 'dart:convert';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

import 'camera_session.dart';

/// Stand-in image bytes used when the device has no camera (simulator).
final Uint8List simulatedImageBytes =
    Uint8List.fromList(utf8.encode('simulated-image'));

/// Live camera preview that fills its parent without stretching.
class CameraPreviewFill extends StatelessWidget {
  const CameraPreviewFill({super.key, required this.controller});

  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    final size = controller.value.previewSize;
    if (size == null) return CameraPreview(controller);
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: size.height,
          height: size.width,
          child: CameraPreview(controller),
        ),
      ),
    );
  }
}

/// Explains the camera permission just in time, and handles denied,
/// permanently denied and no-camera states. Sits below the camera frame so
/// its buttons stay reachable for screen readers.
class CameraAccessPanel extends StatelessWidget {
  const CameraAccessPanel({
    super.key,
    required this.session,
    required this.purpose,
    this.alternative = '',
  });

  final CameraSession session;

  /// Finishes "Wiremit needs your camera to ...".
  final String purpose;

  /// Optional extra sentence, for example "You can also upload a file."
  final String alternative;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, String title, String message, String? action,
        VoidCallback? onAction) = switch (session.state) {
      CameraAccessState.needsExplanation => (
          Icons.photo_camera_outlined,
          'Allow camera access',
          'Wiremit needs your camera to $purpose. Your photos are encrypted '
              'on this phone and deleted once submitted.',
          'Continue',
          session.requestAccess,
        ),
      CameraAccessState.denied => (
          Icons.no_photography_outlined,
          'Camera access is off',
          'Without the camera you cannot $purpose. $alternative',
          'Try again',
          session.requestAccess,
        ),
      CameraAccessState.permanentlyDenied => (
          Icons.no_photography_outlined,
          'Camera access is blocked',
          'Turn the camera on for Wiremit in your phone settings, then come '
              'back. $alternative',
          'Open settings',
          session.openSettings,
        ),
      CameraAccessState.unavailable => (
          Icons.videocam_off_outlined,
          'No camera found',
          'We could not start the camera, so you are seeing a simulated preview. '
              'You can still complete the steps.',
          'Try camera again',
          session.init,
        ),
      _ => (Icons.photo_camera_outlined, '', '', null, null),
    };

    if (title.isEmpty) return const SizedBox.shrink();

    final c = context.wm;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: WmSpacing.md),
      padding: const EdgeInsets.all(WmSpacing.lg),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.card),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: WmSizes.icon, color: c.primary),
              const SizedBox(width: WmSpacing.sm),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    title,
                    style: WmTypography.body.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: WmSpacing.sm),
          Text(
            message.trim(),
            style: WmTypography.caption.copyWith(color: c.textSecondary),
          ),
          if (action != null) ...[
            const SizedBox(height: WmSpacing.md),
            WmButton(label: action, onPressed: onAction, expand: false),
          ],
        ],
      ),
    );
  }
}

class TipChip extends StatelessWidget {
  const TipChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WmSpacing.md,
        vertical: WmSpacing.xs,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(WmRadius.pill),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check, size: 16, color: c.textSecondary),
          const SizedBox(width: WmSpacing.xs),
          Flexible(
            child: Text(
              label,
              style: WmTypography.caption.copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-screen result: icon, title, message and actions at the bottom.
class ResultView extends StatelessWidget {
  const ResultView({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.message,
    required this.actions,
    this.extra,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String message;
  final List<Widget> actions;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(WmSpacing.screen),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: iconBackground,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 44, color: iconColor),
                    ),
                  ),
                  const SizedBox(height: WmSpacing.xl),
                  Semantics(
                    liveRegion: true,
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: WmTypography.title.copyWith(color: c.textPrimary),
                    ),
                  ),
                  const SizedBox(height: WmSpacing.sm),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: WmTypography.body.copyWith(color: c.textSecondary),
                  ),
                  if (extra != null) ...[
                    const SizedBox(height: WmSpacing.lg),
                    extra!,
                  ],
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            WmSpacing.screen,
            WmSpacing.sm,
            WmSpacing.screen,
            WmSpacing.sm,
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: actions),
        ),
      ],
    );
  }
}

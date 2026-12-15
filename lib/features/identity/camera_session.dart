import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

enum CameraAccessState {
  /// Looking at the current permission, without asking.
  checking,

  /// Not asked yet: explain why we need the camera first.
  needsExplanation,

  /// The user said no, but can be asked again.
  denied,

  /// The user said no for good: only the system settings can change it.
  permanentlyDenied,

  starting,
  ready,

  /// No camera on this device (for example a simulator).
  unavailable,
}

/// Owns the camera permission and the camera controller for one screen.
class CameraSession extends ChangeNotifier {
  CameraSession({this.lens = CameraLensDirection.back});

  final CameraLensDirection lens;

  CameraAccessState _state = CameraAccessState.checking;
  CameraController? _controller;
  bool _disposed = false;

  CameraAccessState get state => _state;
  CameraController? get controller => _controller;
  bool get isReady => _state == CameraAccessState.ready;

  void _set(CameraAccessState value) {
    if (_disposed) return;
    _state = value;
    notifyListeners();
  }

  /// Checks the permission without asking. Starts the camera if allowed.
  Future<void> init() async {
    final status = await Permission.camera.status;
    if (status.isGranted) {
      await _start();
    } else if (status.isPermanentlyDenied) {
      _set(CameraAccessState.permanentlyDenied);
    } else {
      _set(CameraAccessState.needsExplanation);
    }
  }

  /// Shows the system prompt. Call this only after explaining why.
  Future<void> requestAccess() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      await _start();
    } else if (status.isPermanentlyDenied) {
      _set(CameraAccessState.permanentlyDenied);
    } else {
      _set(CameraAccessState.denied);
    }
  }

  Future<void> openSettings() async {
    await openAppSettings();
  }

  /// Called when the app comes back to the foreground, for example from the
  /// system settings after the user changed the permission.
  Future<void> recheck() async {
    final waiting = _state == CameraAccessState.denied ||
        _state == CameraAccessState.permanentlyDenied;
    if (waiting) await init();
  }

  Future<void> _start() async {
    _set(CameraAccessState.starting);
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _set(CameraAccessState.unavailable);
        return;
      }
      final description = cameras.firstWhere(
        (c) => c.lensDirection == lens,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        description,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (_disposed) {
        await controller.dispose();
        return;
      }
      _controller = controller;
      _set(CameraAccessState.ready);
    } on Exception {
      _set(CameraAccessState.unavailable);
    }
  }

  /// Takes a photo and returns its bytes, or null if it did not work.
  Future<Uint8List?> capture() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        controller.value.isTakingPicture) {
      return null;
    }
    try {
      final file = await controller.takePicture();
      return await file.readAsBytes();
    } on Exception {
      return null;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _controller?.dispose();
    super.dispose();
  }
}

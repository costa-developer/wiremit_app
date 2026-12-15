import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/files/file_picker_service.dart';
import '../../core/validation/validators.dart';
import 'camera_session.dart';
import 'identity_flow.dart';
import 'identity_widgets.dart';

class DocumentStep extends ConsumerStatefulWidget {
  const DocumentStep({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  ConsumerState<DocumentStep> createState() => _DocumentStepState();
}

class _DocumentStepState extends ConsumerState<DocumentStep>
    with WidgetsBindingObserver {
  final CameraSession _camera = CameraSession();
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _camera.init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _camera.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _camera.recheck();
  }

  bool get _canCapture =>
      !_busy &&
      (_camera.isReady || _camera.state == CameraAccessState.unavailable);

  Future<void> _capture() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final bytes = _camera.isReady
        ? await _camera.capture()
        : (_camera.state == CameraAccessState.unavailable
            ? simulatedImageBytes
            : null);
    if (!mounted) return;
    if (bytes == null) {
      setState(() {
        _busy = false;
        _error = 'We could not take the photo. Please try again.';
      });
      return;
    }
    await ref
        .read(identityFlowProvider.notifier)
        .saveDocument(bytes, fileName: 'document.jpg', isPdf: false);
    HapticFeedback.lightImpact();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _upload({bool imagesOnly = false}) async {
    final file =
        await ref.read(filePickerServiceProvider).pick(imagesOnly: imagesOnly);
    if (file == null || !mounted) return;
    final problem =
        Validators.identityFile(name: file.name, sizeBytes: file.sizeBytes);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() => _error = null);
    await ref.read(identityFlowProvider.notifier).saveDocument(
          file.bytes,
          fileName: file.name,
          isPdf: file.name.toLowerCase().endsWith('.pdf'),
        );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final flow = ref.watch(identityFlowProvider);
    final notifier = ref.read(identityFlowProvider.notifier);
    final doc = flow.document;

    return ListenableBuilder(
      listenable: _camera,
      builder: (context, _) {
        final unavailable = _camera.state == CameraAccessState.unavailable;
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(WmSpacing.screen),
                children: [
                  const WmStepIndicator(
                    current: 1,
                    total: 3,
                    label: 'Identity document',
                  ),
                  const SizedBox(height: WmSpacing.lg),
                  WmSegmentedControl(
                    semanticLabel: 'Document type',
                    labels: [for (final t in DocumentType.values) t.label],
                    selectedIndex:
                        DocumentType.values.indexOf(flow.documentType),
                    onChanged: (i) =>
                        notifier.setDocumentType(DocumentType.values[i]),
                  ),
                  const SizedBox(height: WmSpacing.lg),
                  if (doc == null) ...[
                    WmCameraFrame(
                      shape: WmFrameShape.document,
                      placeholder: unavailable
                          ? 'Simulated camera preview'
                          : 'Camera preview',
                      semanticLabel:
                          'Camera preview. ${flow.documentType.instruction}',
                      child: _camera.isReady
                          ? CameraPreviewFill(controller: _camera.controller!)
                          : null,
                    ),
                    CameraAccessPanel(
                      session: _camera,
                      purpose: 'capture your identity document',
                      alternative: 'You can upload a file instead.',
                    ),
                    const SizedBox(height: WmSpacing.lg),
                    Text(
                      flow.documentType.instruction,
                      textAlign: TextAlign.center,
                      style:
                          WmTypography.body.copyWith(color: c.textPrimary),
                    ),
                    const SizedBox(height: WmSpacing.md),
                    const Wrap(
                      alignment: WrapAlignment.center,
                      spacing: WmSpacing.sm,
                      runSpacing: WmSpacing.sm,
                      children: [
                        TipChip(label: 'No glare'),
                        TipChip(label: 'All corners visible'),
                        TipChip(label: 'In focus'),
                      ],
                    ),
                  ] else
                    _DocumentPreview(
                      document: doc,
                      type: flow.documentType,
                      revision: flow.revision,
                    ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: WmSpacing.md),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style:
                              WmTypography.caption.copyWith(color: c.error),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WmSpacing.screen,
                WmSpacing.sm,
                WmSpacing.screen,
                WmSpacing.sm,
              ),
              child: doc == null
                  ? Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: WmButton(
                              label: 'Upload a file',
                              onPressed: _upload,
                              variant: WmButtonVariant.text,
                              expand: false,
                            ),
                          ),
                        ),
                        _ShutterButton(
                          onTap: _canCapture ? _capture : null,
                        ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: IconButton(
                              tooltip: 'Choose a photo from your gallery',
                              onPressed: () => _upload(imagesOnly: true),
                              iconSize: WmSizes.icon,
                              color: c.textPrimary,
                              icon: const Icon(Icons.photo_library_outlined),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        WmButton(
                          label: 'Continue',
                          onPressed: widget.onContinue,
                        ),
                        const SizedBox(height: WmSpacing.sm),
                        WmButton(
                          label: 'Retake',
                          variant: WmButtonVariant.secondary,
                          onPressed: notifier.clearDocument,
                        ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final color = onTap == null ? c.border : c.primary;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: 'Take photo',
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: Container(
          width: 72,
          height: 72,
          padding: const EdgeInsets.all(WmSpacing.xs),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 3),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
        ),
      ),
    );
  }
}

class _DocumentPreview extends ConsumerWidget {
  const _DocumentPreview({
    required this.document,
    required this.type,
    required this.revision,
  });

  final CapturedDocument document;
  final DocumentType type;
  final int revision;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.wm;
    final image = ref.watch(
      identityImageProvider((name: identityDocumentName, revision: revision)),
    );

    Widget placeholder(IconData icon, String text) => Container(
          color: c.neutralContainer,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(WmSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: c.textSecondary),
              const SizedBox(height: WmSpacing.sm),
              Text(
                text,
                textAlign: TextAlign.center,
                style: WmTypography.caption.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        );

    final Widget content = document.isPdf
        ? placeholder(Icons.picture_as_pdf_outlined, document.fileName)
        : image.when(
            loading: () => const WmSkeleton(height: 200),
            error: (_, _) =>
                placeholder(Icons.image_outlined, 'Photo captured'),
            data: (bytes) => bytes == null
                ? placeholder(Icons.image_outlined, 'Photo captured')
                : Image.memory(
                    bytes,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => placeholder(
                      Icons.image_outlined,
                      'Photo captured (simulated)',
                    ),
                  ),
          );

    return Column(
      children: [
        Semantics(
          label: 'Captured ${type.label}',
          image: true,
          child: AspectRatio(
            aspectRatio: 1.586,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(WmRadius.card),
              child: content,
            ),
          ),
        ),
        const SizedBox(height: WmSpacing.lg),
        Text(
          'Is everything clear and readable? If not, retake the photo.',
          textAlign: TextAlign.center,
          style: WmTypography.body.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

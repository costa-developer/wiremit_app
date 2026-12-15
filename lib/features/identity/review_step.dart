import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import 'identity_flow.dart';

class ReviewStep extends ConsumerWidget {
  const ReviewStep({
    super.key,
    required this.onRetakeDocument,
    required this.onRetakeSelfie,
    required this.onSubmitted,
  });

  final VoidCallback onRetakeDocument;
  final VoidCallback onRetakeSelfie;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.wm;
    final flow = ref.watch(identityFlowProvider);
    final notifier = ref.read(identityFlowProvider.notifier);
    final doc = flow.document;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(WmSpacing.screen),
            children: [
              const WmStepIndicator(current: 3, total: 3, label: 'Review'),
              const SizedBox(height: WmSpacing.xl),
              _PhotoRow(
                imageName: identityDocumentName,
                revision: flow.revision,
                title: flow.documentType.reviewTitle,
                subtitle: (doc?.isPdf ?? false)
                    ? doc!.fileName
                    : 'Clear and readable',
                isPdf: doc?.isPdf ?? false,
                onRetake: onRetakeDocument,
              ),
              const SizedBox(height: WmSpacing.md),
              _PhotoRow(
                imageName: identitySelfieName,
                revision: flow.revision,
                title: 'Selfie check',
                subtitle: 'Liveness passed',
                isPdf: false,
                onRetake: onRetakeSelfie,
              ),
              const SizedBox(height: WmSpacing.xl),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    label: 'I confirm these photos are of me and agree to '
                        'Wiremit checking them to verify my identity',
                    checked: flow.consent,
                    excludeSemantics: true,
                    onTap: () => notifier.setConsent(!flow.consent),
                    child: SizedBox(
                      width: WmSizes.minTouchTarget,
                      height: WmSizes.minTouchTarget,
                      child: Checkbox(
                        value: flow.consent,
                        onChanged: (v) => notifier.setConsent(v ?? false),
                        activeColor: c.primary,
                        checkColor: c.onPrimary,
                        side: BorderSide(
                          color: c.textSecondary,
                          width: WmSizes.iconStroke,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: WmSpacing.md),
                      child: Text(
                        'I confirm these photos are of me and agree to '
                        'Wiremit checking them to verify my identity.',
                        style: WmTypography.body.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: WmSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 18,
                    color: c.textSecondary,
                  ),
                  const SizedBox(width: WmSpacing.sm),
                  Expanded(
                    child: Text(
                      'Your photos are encrypted on this phone and deleted '
                      'once submitted.',
                      style: WmTypography.caption
                          .copyWith(color: c.textSecondary),
                    ),
                  ),
                ],
              ),
              if (flow.submitFailed)
                Padding(
                  padding: const EdgeInsets.only(top: WmSpacing.md),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      'We could not submit your photos. Please try again.',
                      style: WmTypography.caption.copyWith(color: c.error),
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
          child: WmButton(
            label: 'Submit',
            isLoading: flow.submitting,
            onPressed: flow.canSubmit
                ? () async {
                    final ok = await notifier.submit();
                    if (ok && context.mounted) onSubmitted();
                  }
                : null,
          ),
        ),
      ],
    );
  }
}

class _PhotoRow extends ConsumerWidget {
  const _PhotoRow({
    required this.imageName,
    required this.revision,
    required this.title,
    required this.subtitle,
    required this.isPdf,
    required this.onRetake,
  });

  final String imageName;
  final int revision;
  final String title;
  final String subtitle;
  final bool isPdf;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.wm;
    final image =
        ref.watch(identityImageProvider((name: imageName, revision: revision)));

    Widget icon(IconData data) => Container(
          color: c.neutralContainer,
          child: Icon(data, color: c.textSecondary),
        );

    final Widget thumb = isPdf
        ? icon(Icons.picture_as_pdf_outlined)
        : image.when(
            loading: () => const WmSkeleton(height: 56, width: 56),
            error: (_, _) => icon(Icons.image_outlined),
            data: (bytes) => bytes == null
                ? icon(Icons.image_outlined)
                : Image.memory(
                    bytes,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => icon(Icons.image_outlined),
                  ),
          );

    return Container(
      padding: const EdgeInsets.all(WmSpacing.md),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.card),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: 56,
              height: 56,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(WmRadius.input),
                child: thumb,
              ),
            ),
          ),
          const SizedBox(width: WmSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: WmTypography.body.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: WmTypography.caption.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          WmButton(
            label: 'Retake',
            semanticLabel: 'Retake $title',
            onPressed: onRetake,
            variant: WmButtonVariant.text,
            expand: false,
          ),
        ],
      ),
    );
  }
}

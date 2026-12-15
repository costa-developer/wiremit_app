import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

/// Every wm_ui component in each of its states, in light and dark.
class ComponentGalleryScreen extends StatelessWidget {
  const ComponentGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Component gallery')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(WmSpacing.screen),
          children: [
            _ThemePanel(name: 'Light', theme: WmTheme.light),
            const SizedBox(height: WmSpacing.xl),
            _ThemePanel(name: 'Dark', theme: WmTheme.dark),
          ],
        ),
      ),
    );
  }
}

class _ThemePanel extends StatelessWidget {
  const _ThemePanel({required this.name, required this.theme});

  final String name;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: theme,
      child: Builder(
        builder: (context) {
          final c = context.wm;
          return Material(
            color: c.background,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(WmRadius.card),
              side: BorderSide(color: c.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(WmSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      '$name theme',
                      style: WmTypography.title.copyWith(color: c.textPrimary),
                    ),
                  ),
                  const SizedBox(height: WmSpacing.lg),
                  _Section('Buttons', [
                    _Labeled(
                      'Primary: enabled',
                      WmButton(label: 'Continue', onPressed: () {}),
                    ),
                    const _Labeled(
                      'Primary: disabled',
                      WmButton(label: 'Continue', onPressed: null),
                    ),
                    _Labeled(
                      'Primary: loading',
                      WmButton(
                        label: 'Submitting',
                        isLoading: true,
                        onPressed: () {},
                      ),
                    ),
                    _Labeled(
                      'Secondary: enabled',
                      WmButton(
                        label: 'Retake',
                        variant: WmButtonVariant.secondary,
                        onPressed: () {},
                      ),
                    ),
                    const _Labeled(
                      'Secondary: disabled',
                      WmButton(
                        label: 'Retake',
                        variant: WmButtonVariant.secondary,
                        onPressed: null,
                      ),
                    ),
                    _Labeled(
                      'Text: enabled',
                      WmButton(
                        label: 'Cancel',
                        variant: WmButtonVariant.text,
                        expand: false,
                        onPressed: () {},
                      ),
                    ),
                    const _Labeled(
                      'Text: disabled',
                      WmButton(
                        label: 'Cancel',
                        variant: WmButtonVariant.text,
                        expand: false,
                        onPressed: null,
                      ),
                    ),
                  ]),
                  _Section('Wallet buttons', [
                    _Labeled(
                      'Apple Wallet',
                      WmWalletButton(
                        provider: WmWalletProvider.apple,
                        onPressed: () {},
                      ),
                    ),
                    _Labeled(
                      'Google Wallet',
                      WmWalletButton(
                        provider: WmWalletProvider.google,
                        onPressed: () {},
                      ),
                    ),
                    const _Labeled(
                      'Disabled',
                      WmWalletButton(
                        provider: WmWalletProvider.google,
                        onPressed: null,
                      ),
                    ),
                  ]),
                  const _Section('Amount display', [
                    _Labeled('Shown', WmAmountDisplay(minorUnits: 124050)),
                    _Labeled(
                      'Hidden',
                      WmAmountDisplay(minorUnits: 124050, hidden: true),
                    ),
                  ]),
                  const _Section('Status chips', [
                    Wrap(
                      spacing: WmSpacing.sm,
                      runSpacing: WmSpacing.sm,
                      children: [
                        WmStatusChip(status: WmStatus.pending),
                        WmStatusChip(status: WmStatus.paid),
                        WmStatusChip(status: WmStatus.active),
                        WmStatusChip(status: WmStatus.failed),
                        WmStatusChip(status: WmStatus.cancelled),
                        WmStatusChip(
                          status: WmStatus.active,
                          label: 'In Apple Wallet',
                        ),
                      ],
                    ),
                  ]),
                  const _Section('Card tile', [
                    _Labeled(
                      'Full, number masked',
                      WmCardTile(
                        last4: '4417',
                        holderName: 'Tendai Gumunyu',
                        expiry: '08/29',
                      ),
                    ),
                    _Labeled(
                      'Compact',
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: 156,
                          child: WmCardTile(
                            last4: '4417',
                            holderName: 'Tendai Gumunyu',
                            expiry: '08/29',
                            compact: true,
                          ),
                        ),
                      ),
                    ),
                    _Labeled(
                      'Details revealed (sample number)',
                      WmCardTile(
                        last4: '4417',
                        holderName: 'Tendai Gumunyu',
                        expiry: '08/29',
                        revealedNumber: '4000 0012 3456 4417',
                      ),
                    ),
                    _Labeled('Thumbnail', WmCardThumbnail(last4: '4417')),
                  ]),
                  _Section('List row and avatar', [
                    const _Labeled(
                      'Plain',
                      WmListRow(title: 'Daily spending', subtitle: 'Resets at midnight'),
                    ),
                    const _Labeled(
                      'With avatar and status',
                      WmListRow(
                        leading: WmInitialsAvatar(name: 'Tariro Moyo'),
                        title: 'Tariro M.',
                        subtitle: 'Today, 08:12',
                        trailing: WmStatusChip(status: WmStatus.pending),
                      ),
                    ),
                    _Labeled(
                      'Tappable',
                      WmListRow(
                        title: 'Component gallery',
                        trailing: Icon(
                          Icons.chevron_right,
                          color: c.textSecondary,
                        ),
                        onTap: () {},
                      ),
                    ),
                    const _Labeled(
                      'Avatar, large',
                      WmInitialsAvatar(name: 'Tendai Gumunyu', size: 56),
                    ),
                  ]),
                  const _Section('Segmented control', [_SegmentedDemo()]),
                  const _Section('Code input', [_CodeDemo()]),
                  const _Section('Camera frame', [
                    _Labeled(
                      'Document, no camera',
                      WmCameraFrame(placeholder: 'Camera preview'),
                    ),
                    _Labeled(
                      'Face, 60% progress',
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: 160,
                          child: WmCameraFrame(
                            shape: WmFrameShape.face,
                            progress: 0.6,
                            placeholder: 'Front camera',
                          ),
                        ),
                      ),
                    ),
                  ]),
                  const _Section('Step indicator', [
                    _Labeled(
                      'Step 1 of 3',
                      WmStepIndicator(
                        current: 1,
                        total: 3,
                        label: 'Identity document',
                      ),
                    ),
                    _Labeled(
                      'Step 3 of 3',
                      WmStepIndicator(current: 3, total: 3, label: 'Review'),
                    ),
                  ]),
                  const _Section('Skeleton', [
                    Row(
                      children: [
                        WmSkeleton(circle: true, height: 44),
                        SizedBox(width: WmSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              WmSkeleton(width: 140, height: 14),
                              SizedBox(height: WmSpacing.sm),
                              WmSkeleton(width: 90, height: 12),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ]),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Padding(
      padding: const EdgeInsets.only(bottom: WmSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: WmTypography.heading.copyWith(color: c.textPrimary),
            ),
          ),
          Divider(height: WmSpacing.lg, color: c.border),
          ...children,
        ],
      ),
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled(this.label, this.child);

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: WmSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: WmTypography.caption.copyWith(
              color: context.wm.textSecondary,
            ),
          ),
          const SizedBox(height: WmSpacing.xs),
          child,
        ],
      ),
    );
  }
}

class _SegmentedDemo extends StatefulWidget {
  const _SegmentedDemo();

  @override
  State<_SegmentedDemo> createState() => _SegmentedDemoState();
}

class _SegmentedDemoState extends State<_SegmentedDemo> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return WmSegmentedControl(
      semanticLabel: 'Document type',
      labels: const ['Passport', 'National ID', 'Licence'],
      selectedIndex: _selected,
      onChanged: (i) => setState(() => _selected = i),
    );
  }
}

class _CodeDemo extends StatefulWidget {
  const _CodeDemo();

  @override
  State<_CodeDemo> createState() => _CodeDemoState();
}

class _CodeDemoState extends State<_CodeDemo> {
  final _empty = TextEditingController();
  final _filled = TextEditingController(text: '481');
  final _error = TextEditingController(text: '000000');

  @override
  void dispose() {
    _empty.dispose();
    _filled.dispose();
    _error.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Labeled(
          'Empty',
          WmCodeInput(controller: _empty, label: 'Verification code'),
        ),
        _Labeled(
          'Partly filled',
          WmCodeInput(controller: _filled, label: 'Verification code'),
        ),
        _Labeled(
          'Error',
          WmCodeInput(
            controller: _error,
            label: 'Verification code',
            errorText: 'That code is not right. 2 attempts left.',
          ),
        ),
      ],
    );
  }
}

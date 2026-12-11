import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import '../tokens/wm_typography.dart';

/// One-time code field drawn as separate boxes. A single invisible
/// TextField sits on top, so paste, SMS autofill and the keyboard all work.
/// Label sits above the boxes and the error message below, as in the brief.
class WmCodeInput extends StatefulWidget {
  const WmCodeInput({
    super.key,
    this.length = 6,
    this.controller,
    this.onChanged,
    this.onCompleted,
    this.label,
    this.errorText,
    this.enabled = true,
    this.autofocus = false,
  });

  final int length;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final String? label;
  final String? errorText;
  final bool enabled;
  final bool autofocus;

  @override
  State<WmCodeInput> createState() => _WmCodeInputState();
}

class _WmCodeInputState extends State<WmCodeInput> {
  TextEditingController? _internal;
  final FocusNode _focus = FocusNode();

  TextEditingController get _controller =>
      widget.controller ?? (_internal ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    _internal?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final hasError = widget.errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: WmSpacing.sm),
            child: Text(
              widget.label!,
              style: WmTypography.caption.copyWith(color: c.textSecondary),
            ),
          ),
        Stack(
          children: [
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (context, value, _) {
                final text = value.text;
                final activeIndex = math.min(text.length, widget.length - 1);
                return ExcludeSemantics(
                  child: Row(
                    children: [
                      for (var i = 0; i < widget.length; i++) ...[
                        if (i > 0) const SizedBox(width: WmSpacing.sm),
                        Expanded(
                          child: _CodeBox(
                            char: i < text.length ? text[i] : '',
                            active: _focus.hasFocus && i == activeIndex,
                            error: hasError,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
            Positioned.fill(
              child: Semantics(
                textField: true,
                label: widget.label ?? 'Verification code',
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  autofocus: widget.autofocus,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  showCursor: false,
                  enableInteractiveSelection: false,
                  cursorColor: Colors.transparent,
                  style: const TextStyle(color: Colors.transparent),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    counterText: '',
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (value) {
                    widget.onChanged?.call(value);
                    if (value.length == widget.length) {
                      widget.onCompleted?.call(value);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: WmSpacing.sm),
            child: Semantics(
              liveRegion: true,
              child: Text(
                widget.errorText!,
                style: WmTypography.caption.copyWith(color: c.error),
              ),
            ),
          ),
      ],
    );
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({
    required this.char,
    required this.active,
    required this.error,
  });

  final String char;
  final bool active;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final borderColor = error ? c.error : (active ? c.primary : c.border);

    return AnimatedContainer(
      duration: WmMotion.of(context),
      curve: WmMotion.curve,
      constraints: const BoxConstraints(minHeight: 56),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.input),
        border: Border.all(color: borderColor, width: WmSizes.iconStroke),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          char,
          style: WmTypography.title.copyWith(color: c.textPrimary),
        ),
      ),
    );
  }
}

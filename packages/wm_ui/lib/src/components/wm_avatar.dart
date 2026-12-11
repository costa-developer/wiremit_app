import 'package:flutter/material.dart';

import '../tokens/wm_theme.dart';
import '../tokens/wm_typography.dart';

/// Round avatar. Shows [image] when given, otherwise (or if the image fails
/// to load) the initials. Decorative: screen readers skip it.
class WmInitialsAvatar extends StatelessWidget {
  const WmInitialsAvatar({
    super.key,
    required this.name,
    this.size = 44,
    this.image,
  });

  final String name;
  final double size;
  final ImageProvider? image;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.neutralContainer,
        shape: BoxShape.circle,
      ),
      child: Text(
        _initials,
        style: WmTypography.body.copyWith(
          color: c.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );

    if (image == null) return ExcludeSemantics(child: fallback);

    return ExcludeSemantics(
      child: ClipOval(
        child: Image(
          image: image!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
        ),
      ),
    );
  }
}

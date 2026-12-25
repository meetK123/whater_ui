import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Frosted-glass surface inspired by Apple / Nothing OS aesthetics.
/// Keep blur sigma within 10–15 and avoid placing inside fast-scrolling lists.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 24,
    this.blurSigma = 12,
    this.tintColor = const Color(0x14FFFFFF),
    this.borderColor = AppTheme.glassBorder,
    this.enableBlur = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blurSigma;
  final Color tintColor;
  final Color borderColor;
  final bool enableBlur;

  @override
  Widget build(BuildContext context) {
    final topColor = Color.alphaBlend(tintColor, const Color(0xB8182235));
    final bottomColor = Color.alphaBlend(tintColor, const Color(0x9C111929));
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [topColor, bottomColor],
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: child,
    );

    if (!enableBlur) {
      return ClipRRect(
        clipBehavior: Clip.hardEdge,
        borderRadius: BorderRadius.circular(borderRadius),
        child: content,
      );
    }

    return RepaintBoundary(
      child: ClipRRect(
        clipBehavior: Clip.hardEdge,
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: content,
        ),
      ),
    );
  }
}

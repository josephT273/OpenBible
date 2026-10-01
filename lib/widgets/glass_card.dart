import 'package:flutter/material.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/widgets/app_card.dart';

/// Legacy GlassCard wrapper migrated to Material 3 [AppCard].
/// Removes GPU-heavy BackdropFilter blur while maintaining full backwards
/// compatibility with existing call sites.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? borderColor;
  final double? borderRadius;
  final List<BoxShadow>? shadows;
  final Color? color;
  final VoidCallback? onTap;
  final double? blurSigma;
  final double? opacity;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.color,
    this.onTap,
    this.blurSigma,
    this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: padding,
      margin: margin,
      color: color,
      borderColor: borderColor,
      borderRadius: borderRadius ?? AppRadius.lg,
      onTap: onTap,
      child: child,
    );
  }
}

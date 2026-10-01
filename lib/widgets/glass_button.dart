import 'package:flutter/material.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';

/// Legacy GlassButton migrated to solid surface without glassmorphic blur.
class GlassButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final Color? color;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? blurSigma;
  final double? opacity;

  const GlassButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.color,
    this.borderRadius,
    this.padding,
    this.blurSigma,
    this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;
    final baseColor = color ?? Theme.of(context).colorScheme.primary;
    final double radius = borderRadius ?? AppRadius.md;
    final borderCol = themeColors.divider.withValues(alpha: 0.3);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onPressed,
        child: Container(
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: borderCol, width: 0.5),
          ),
          child: child,
        ),
      ),
    );
  }
}

import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';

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
    final baseColor = color ?? CupertinoTheme.of(context).primaryColor;
    
    final double activeOpacity = opacity ?? GlassTokens.opacity;
    final double activeBlur = blurSigma ?? GlassTokens.blurSigma;
    final double radius = borderRadius ?? GlassRadius.medium;
    
    final borderCol = themeColors.divider.withValues(alpha: GlassTokens.borderOpacity);

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: activeBlur, sigmaY: activeBlur),
          child: Container(
            padding: padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: baseColor.withValues(alpha: activeOpacity),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: borderCol, width: 0.5),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

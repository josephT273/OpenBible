import 'package:flutter/material.dart';
import 'package:openbible/theme/tokens.dart';

/// Modern Material 3 Card component for OpenBible.
/// Replaces GlassCard, eliminating GPU-heavy BackdropFilter blur while
/// providing tonal elevation, rounded corners (16dp), subtle outline borders,
/// and Material touch ripple effects.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;
  final double borderRadius;
  final double? elevation;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Clip clipBehavior;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.borderColor,
    this.borderRadius = AppRadius.lg,
    this.elevation,
    this.onTap,
    this.onLongPress,
    this.clipBehavior = Clip.antiAlias,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final cardColor = color ?? colorScheme.surfaceContainerLow;
    final borderSide = BorderSide(
      color: borderColor ?? colorScheme.outlineVariant.withValues(alpha: 0.5),
      width: 1,
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      side: borderSide,
    );

    Widget content = padding != null
        ? Padding(padding: padding!, child: child)
        : Padding(padding: AppSpacing.cardPadding, child: child);

    if (onTap != null || onLongPress != null) {
      content = InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(borderRadius),
        child: content,
      );
    }

    return Card(
      margin: margin ?? const EdgeInsets.only(bottom: AppSpacing.md),
      elevation: elevation ?? 0,
      color: cardColor,
      shape: shape,
      clipBehavior: clipBehavior,
      child: content,
    );
  }
}

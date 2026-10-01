import 'package:flutter/material.dart';
import 'package:openbible/widgets/app_bottom_sheet.dart';

/// Legacy GlassBottomSheet wrapper migrated to Material 3 [AppBottomSheet].
class GlassBottomSheet extends StatelessWidget {
  final String title;
  final Widget child;
  final double? maxHeight;
  final double? blurSigma;
  final double? opacity;
  final Widget? bottom;

  const GlassBottomSheet({
    super.key,
    required this.title,
    required this.child,
    this.maxHeight,
    this.blurSigma,
    this.opacity,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      title: title,
      maxHeight: maxHeight,
      bottom: bottom,
      child: child,
    );
  }

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Widget child,
    double? maxHeight,
    double? blurSigma,
    double? opacity,
    Widget? bottom,
  }) {
    return AppBottomSheet.show<T>(
      context,
      title: title,
      maxHeight: maxHeight,
      bottom: bottom,
      child: child,
    );
  }
}

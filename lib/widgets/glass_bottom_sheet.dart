import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';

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
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = context.appThemeColors.textPrimary;

    final double activeOpacity = opacity ?? GlassTokens.opacity;
    final double activeBlur = blurSigma ?? GlassTokens.blurSigma;

    final borderCol = context.appThemeColors.divider.withValues(
      alpha: GlassTokens.borderOpacity,
    );

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(GlassRadius.xl),
        topRight: Radius.circular(GlassRadius.xl),
      ),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: activeBlur, sigmaY: activeBlur),
        child: Container(
          decoration: BoxDecoration(
            color: surface.withValues(alpha: activeOpacity),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(GlassRadius.xl),
              topRight: Radius.circular(GlassRadius.xl),
            ),
            border: Border(top: BorderSide(color: borderCol, width: 0.5)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: AppFontSize.title,
                            fontWeight: AppFontWeight.semibold,
                            color: label,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.pop(context),
                        child: const Icon(CupertinoIcons.xmark_circle),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 0.5,
                  color: context.appThemeColors.divider.withValues(alpha: 0.3),
                ),

                Flexible(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight:
                          maxHeight ?? MediaQuery.of(context).size.height * 0.6,
                    ),
                    child: child,
                  ),
                ),
                if (bottom != null) ...[
                  Container(
                    height: 0.5,
                    color: context.appThemeColors.divider.withValues(
                      alpha: 0.3,
                    ),
                  ),
                  SafeArea(top: false, child: bottom!),
                ],
              ],
            ),
          ),
        ),
      ),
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
    return showCupertinoModalPopup<T>(
      context: context,
      barrierColor: CupertinoColors.black.withValues(alpha: 0.15),
      builder: (_) => GlassBottomSheet(
        title: title,
        maxHeight: maxHeight,
        blurSigma: blurSigma,
        opacity: opacity,
        bottom: bottom,
        child: child,
      ),
    );
  }
}

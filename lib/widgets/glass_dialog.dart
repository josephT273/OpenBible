import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';

class GlassDialog extends StatelessWidget {
  final Widget? title;
  final Widget? content;
  final List<Widget> actions;
  final double? blurSigma;
  final double? opacity;

  const GlassDialog({
    super.key,
    this.title,
    this.content,
    required this.actions,
    this.blurSigma,
    this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final double activeOpacity = opacity ?? GlassTokens.opacity;
    final double activeBlur = blurSigma ?? GlassTokens.blurSigma;
    
    final borderCol = context.appThemeColors.divider.withValues(alpha: GlassTokens.borderOpacity);
    final dividerCol = context.appThemeColors.divider.withValues(alpha: 0.3);

    return Center(
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.xxl),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(GlassRadius.large),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: activeBlur, sigmaY: activeBlur),
            child: Container(
              width: 270, // Standard Cupertino dialog width
              decoration: BoxDecoration(
                color: surface.withValues(alpha: activeOpacity),
                borderRadius: BorderRadius.circular(GlassRadius.large),
                border: Border.all(color: borderCol, width: 0.5),
                boxShadow: GlassTokens.shadows(CupertinoColors.black),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (title != null) ...[
                          DefaultTextStyle(
                            style: TextStyle(
                              fontSize: AppFontSize.title,
                              fontWeight: AppFontWeight.semibold,
                              color: context.appThemeColors.textPrimary,
                              decoration: TextDecoration.none,
                            ),
                            textAlign: TextAlign.center,
                            child: title!,
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (content != null)
                          DefaultTextStyle(
                            style: TextStyle(
                              fontSize: AppFontSize.caption + 1,
                              fontWeight: AppFontWeight.regular,
                              color: context.appThemeColors.textSecondary,
                              decoration: TextDecoration.none,
                            ),
                            textAlign: TextAlign.center,
                            child: content!,
                          ),
                      ],
                    ),
                  ),
                  Container(height: 0.5, color: dividerCol),
                  _buildActions(dividerCol),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActions(Color dividerColor) {
    if (actions.isEmpty) return const SizedBox.shrink();
    if (actions.length == 2) {
      return Row(
        children: [
          Expanded(child: actions[0]),
          Container(width: 0.5, height: 44, color: dividerColor),
          Expanded(child: actions[1]),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(actions.length, (i) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            actions[i],
            if (i < actions.length - 1)
              Container(height: 0.5, color: dividerColor),
          ],
        );
      }),
    );
  }

  static Future<T?> show<T>(
    BuildContext context, {
    Widget? title,
    Widget? content,
    required List<Widget> actions,
    double? blurSigma,
    double? opacity,
  }) {
    return showCupertinoDialog<T>(
      context: context,
      barrierDismissible: false,
      builder: (_) => GlassDialog(
        title: title,
        content: content,
        actions: actions,
        blurSigma: blurSigma,
        opacity: opacity,
      ),
    );
  }
}

class GlassDialogAction extends StatelessWidget {
  final Widget child;
  final VoidCallback onPressed;
  final bool isDefaultAction;
  final bool isDestructiveAction;

  const GlassDialogAction({
    super.key,
    required this.child,
    required this.onPressed,
    this.isDefaultAction = false,
    this.isDestructiveAction = false,
  });

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final destructive = CupertinoColors.systemRed;

    Color labelColor = primary;
    if (isDestructiveAction) {
      labelColor = destructive;
    }

    return CupertinoButton(
      padding: const EdgeInsets.symmetric(vertical: 12),
      onPressed: onPressed,
      minimumSize: const Size(0, 44),
      child: DefaultTextStyle(
        style: TextStyle(
          fontSize: 16,
          fontWeight: isDefaultAction ? AppFontWeight.semibold : AppFontWeight.regular,
          color: labelColor,
          decoration: TextDecoration.none,
        ),
        child: child,
      ),
    );
  }
}

import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';

class AppBottomSheet extends StatelessWidget {
  final String title;
  final Widget child;
  final double? maxHeight;

  const AppBottomSheet({
    super.key,
    required this.title,
    required this.child,
    this.maxHeight,
  });

  @override
  Widget build(BuildContext context) {
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = context.appThemeColors.textPrimary;

    return Container(
      color: surface,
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
              color: context.appThemeColors.divider,
            ),
            if (maxHeight != null)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight!),
                child: child,
              )
            else
              child,
          ],
        ),
      ),
    );
  }

  static Future<T?> show<T>(BuildContext context, {
    required String title,
    required Widget child,
    double? maxHeight,
  }) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (_) => AppBottomSheet(
        title: title,
        maxHeight: maxHeight,
        child: child,
      ),
    );
  }
}

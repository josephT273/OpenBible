import 'package:flutter/material.dart';
import 'package:openbible/theme/tokens.dart';

/// Modern Material 3 Bottom Sheet component for OpenBible.
/// Replaces GlassBottomSheet with M3 bottom sheet styling, drag handle,
/// top corners (28dp), surfaceContainerLow background, and responsive sizing.
class AppBottomSheet extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? bottom;
  final double? maxHeight;
  final Widget? leading;
  final List<Widget>? actions;

  const AppBottomSheet({
    super.key,
    required this.title,
    required this.child,
    this.bottom,
    this.maxHeight,
    this.leading,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mediaQuery = MediaQuery.of(context);

    final effectiveMaxHeight = maxHeight ?? (mediaQuery.size.height * 0.75);

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
              child: Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  ...?actions,
                  IconButton(
                    icon: const Icon(Icons.close),
                    iconSize: 20,
                    color: colorScheme.onSurfaceVariant,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              color: colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
            // Content
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: effectiveMaxHeight,
                ),
                child: child,
              ),
            ),
            // Bottom action area
            if (bottom != null) ...[
              Divider(
                height: 1,
                color: colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
              bottom!,
            ],
          ],
        ),
      ),
    );
  }

  /// Convenience helper to display the bottom sheet
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Widget child,
    Widget? bottom,
    double? maxHeight,
    Widget? leading,
    List<Widget>? actions,
    bool isScrollControlled = true,
    bool isDismissible = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AppBottomSheet(
          title: title,
          bottom: bottom,
          maxHeight: maxHeight,
          leading: leading,
          actions: actions,
          child: child,
        ),
      ),
    );
  }
}

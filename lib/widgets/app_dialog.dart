import 'package:flutter/material.dart';

/// Modern Material 3 Dialog component for OpenBible.
/// Replaces GlassDialog with M3 AlertDialog styling (28dp corners,
/// surfaceContainerHigh background, standard padding and action buttons).
class AppDialog extends StatelessWidget {
  final Widget? title;
  final Widget? content;
  final List<Widget> actions;
  final EdgeInsetsGeometry? contentPadding;

  const AppDialog({
    super.key,
    this.title,
    this.content,
    required this.actions,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
      backgroundColor: colorScheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      title: title != null
          ? DefaultTextStyle(
              style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ) ??
                  TextStyle(color: colorScheme.onSurface),
              child: title!,
            )
          : null,
      content: content != null
          ? DefaultTextStyle(
              style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ) ??
                  TextStyle(color: colorScheme.onSurfaceVariant),
              child: content!,
            )
          : null,
      contentPadding: contentPadding ??
          const EdgeInsets.fromLTRB(24.0, 16.0, 24.0, 24.0),
      actionsPadding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
      actions: actions,
    );
  }

  /// Convenience helper to display the dialog
  static Future<T?> show<T>(
    BuildContext context, {
    Widget? title,
    Widget? content,
    required List<Widget> actions,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => AppDialog(
        title: title,
        content: content,
        actions: actions,
      ),
    );
  }
}

/// Material 3 action button for [AppDialog].
class AppDialogAction extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final bool isDefaultAction;
  final bool isDestructiveAction;

  const AppDialogAction({
    super.key,
    required this.child,
    required this.onPressed,
    this.isDefaultAction = false,
    this.isDestructiveAction = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (isDestructiveAction) {
      return TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.error,
        ),
        child: child,
      );
    }

    if (isDefaultAction) {
      return FilledButton(
        onPressed: onPressed,
        child: child,
      );
    }

    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: colorScheme.primary,
      ),
      child: child,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:openbible/widgets/app_dialog.dart';

/// Legacy GlassDialog wrapper migrated to Material 3 [AppDialog].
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
    return AppDialog(
      title: title,
      content: content,
      actions: actions,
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
    return AppDialog.show<T>(
      context,
      title: title,
      content: content,
      actions: actions,
    );
  }
}

/// Legacy GlassDialogAction wrapper migrated to Material 3 [AppDialogAction].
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
    return AppDialogAction(
      onPressed: onPressed,
      isDefaultAction: isDefaultAction,
      isDestructiveAction: isDestructiveAction,
      child: child,
    );
  }
}

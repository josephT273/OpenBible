import 'package:flutter/material.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/widgets/app_top_bar.dart';

/// Legacy GlassNavigationBar wrapper migrated to Material 3 [AppTopBar].
class GlassNavigationBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? leading;
  final Widget? middle;
  final Widget? trailing;
  final String? previousPageTitle;
  final bool automaticallyImplyLeading;
  final Border? border;
  final Color? backgroundColor;
  final double? blurSigma;
  final double? opacity;

  const GlassNavigationBar({
    super.key,
    this.leading,
    this.middle,
    this.trailing,
    this.previousPageTitle,
    this.automaticallyImplyLeading = true,
    this.border,
    this.backgroundColor,
    this.blurSigma,
    this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;
    final baseColor = backgroundColor ?? themeColors.navBarBackground;

    return AppTopBar(
      leading: leading,
      title: middle,
      actions: trailing != null ? [trailing!] : null,
      automaticallyImplyLeading: automaticallyImplyLeading,
      backgroundColor: baseColor,
      bottom: border != null
          ? PreferredSize(
              preferredSize: const Size.fromHeight(0.5),
              child: Container(
                decoration: BoxDecoration(border: border),
              ),
            )
          : null,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(44.0);
}

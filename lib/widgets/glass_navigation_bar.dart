import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';

class GlassNavigationBar extends StatelessWidget implements ObstructingPreferredSizeWidget {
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
    final double activeOpacity = opacity ?? GlassTokens.opacity;
    final double activeBlur = blurSigma ?? GlassTokens.blurSigma;
    
    final borderCol = themeColors.divider.withValues(alpha: GlassTokens.borderOpacity);
    final activeBorder = border ?? Border(
      bottom: BorderSide(
        color: borderCol,
        width: 0.5,
      ),
    );

    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: activeBlur, sigmaY: activeBlur),
        child: Container(
          color: baseColor.withValues(alpha: activeOpacity),
          child: CupertinoNavigationBar(
            leading: leading,
            middle: middle,
            trailing: trailing,
            previousPageTitle: previousPageTitle,
            automaticallyImplyLeading: automaticallyImplyLeading,
            backgroundColor: CupertinoColors.transparent,
            border: activeBorder,
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(44.0);

  @override
  bool shouldFullyObstruct(BuildContext context) => true;
}

import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/theme_presets.dart';

CupertinoThemeData buildThemeData(AppThemeColors colors) {
  return CupertinoThemeData(
    brightness: colors.brightness,
    primaryColor: colors.primary,
    primaryContrastingColor: colors.primary.computeLuminance() < 0.5
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF000000),
    scaffoldBackgroundColor: colors.background,
    barBackgroundColor: colors.navBarBackground,
    textTheme: CupertinoTextThemeData(
      primaryColor: colors.primary,
      textStyle: TextStyle(
        inherit: false,
        color: colors.textPrimary,
        fontSize: 16,
        decoration: TextDecoration.none,
      ),
      navTitleTextStyle: TextStyle(
        inherit: false,
        color: colors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        decoration: TextDecoration.none,
      ),
      navLargeTitleTextStyle: TextStyle(
        inherit: false,
        color: colors.textPrimary,
        fontSize: 34,
        fontWeight: FontWeight.w700,
        decoration: TextDecoration.none,
      ),
      actionTextStyle: TextStyle(
        inherit: false,
        color: colors.primary,
        fontSize: 16,
        decoration: TextDecoration.none,
      ),
      tabLabelTextStyle: TextStyle(
        inherit: false,
        color: colors.textSecondary,
        fontSize: 10,
        decoration: TextDecoration.none,
      ),
    ),
  );
}

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:openbible/theme/theme_presets.dart';
import 'package:openbible/theme/tokens.dart';

/// Extension for specialized scripture reading tokens.
class BibleReaderTheme extends ThemeExtension<BibleReaderTheme> {
  final Color verseNumberColor;
  final Color verseSelectedBackground;
  final Color verseHighlightDefault;
  final Color crossRefBadgeColor;
  final Color wordsOfChristColor;
  final List<Color> bookmarkPalette;

  const BibleReaderTheme({
    required this.verseNumberColor,
    required this.verseSelectedBackground,
    required this.verseHighlightDefault,
    required this.crossRefBadgeColor,
    required this.wordsOfChristColor,
    required this.bookmarkPalette,
  });

  @override
  BibleReaderTheme copyWith({
    Color? verseNumberColor,
    Color? verseSelectedBackground,
    Color? verseHighlightDefault,
    Color? crossRefBadgeColor,
    Color? wordsOfChristColor,
    List<Color>? bookmarkPalette,
  }) {
    return BibleReaderTheme(
      verseNumberColor: verseNumberColor ?? this.verseNumberColor,
      verseSelectedBackground:
          verseSelectedBackground ?? this.verseSelectedBackground,
      verseHighlightDefault:
          verseHighlightDefault ?? this.verseHighlightDefault,
      crossRefBadgeColor: crossRefBadgeColor ?? this.crossRefBadgeColor,
      wordsOfChristColor: wordsOfChristColor ?? this.wordsOfChristColor,
      bookmarkPalette: bookmarkPalette ?? this.bookmarkPalette,
    );
  }

  @override
  BibleReaderTheme lerp(ThemeExtension<BibleReaderTheme>? other, double t) {
    if (other is! BibleReaderTheme) return this;
    return BibleReaderTheme(
      verseNumberColor:
          Color.lerp(verseNumberColor, other.verseNumberColor, t)!,
      verseSelectedBackground:
          Color.lerp(verseSelectedBackground, other.verseSelectedBackground, t)!,
      verseHighlightDefault:
          Color.lerp(verseHighlightDefault, other.verseHighlightDefault, t)!,
      crossRefBadgeColor:
          Color.lerp(crossRefBadgeColor, other.crossRefBadgeColor, t)!,
      wordsOfChristColor:
          Color.lerp(wordsOfChristColor, other.wordsOfChristColor, t)!,
      bookmarkPalette: other.bookmarkPalette,
    );
  }
}

/// Builds a Material 3 [ColorScheme] from [AppThemeColors].
ColorScheme buildColorScheme(AppThemeColors colors) {
  final isDark = colors.brightness == Brightness.dark;
  final onPrimary = colors.primary.computeLuminance() < 0.5
      ? const Color(0xFFFFFFFF)
      : const Color(0xFF000000);
  final onSecondary = colors.secondary.computeLuminance() < 0.5
      ? const Color(0xFFFFFFFF)
      : const Color(0xFF000000);

  return ColorScheme(
    brightness: colors.brightness,
    primary: colors.primary,
    onPrimary: onPrimary,
    primaryContainer: isDark
        ? colors.primary.withValues(alpha: 0.25)
        : colors.primary.withValues(alpha: 0.12),
    onPrimaryContainer: isDark ? colors.textPrimary : colors.primary,
    secondary: colors.secondary,
    onSecondary: onSecondary,
    secondaryContainer: colors.secondary.withValues(alpha: 0.16),
    onSecondaryContainer: colors.textPrimary,
    tertiary: colors.secondary,
    onTertiary: onSecondary,
    surface: colors.background,
    onSurface: colors.textPrimary,
    surfaceContainerLowest: isDark ? colors.background : colors.surface,
    surfaceContainerLow: colors.cardBackground,
    surfaceContainer: colors.surface,
    surfaceContainerHigh: isDark
        ? colors.cardBackground.withValues(alpha: 0.85)
        : colors.surface.withValues(alpha: 0.92),
    surfaceContainerHighest: colors.divider.withValues(alpha: 0.5),
    onSurfaceVariant: colors.textSecondary,
    outline: colors.divider,
    outlineVariant: colors.divider.withValues(alpha: 0.35),
    error: isDark ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A),
    onError: isDark ? const Color(0xFF690005) : const Color(0xFFFFFFFF),
    errorContainer: isDark ? const Color(0xFF93000A) : const Color(0xFFFFDAD6),
    onErrorContainer: isDark ? const Color(0xFFFFDAD6) : const Color(0xFF410002),
  );
}

/// Builds a Material 3 [ThemeData] from [AppThemeColors].
ThemeData buildThemeData(AppThemeColors colors) {
  final colorScheme = buildColorScheme(colors);
  final isDark = colors.brightness == Brightness.dark;

  final textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: 'Batangas',
      fontSize: 32,
      fontWeight: FontWeight.w700,
      color: colors.textPrimary,
      letterSpacing: -0.25,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'Batangas',
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: colors.textPrimary,
    ),
    titleLarge: TextStyle(
      fontFamily: 'Benaiah',
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: colors.textPrimary,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: colors.textPrimary,
      letterSpacing: 0.15,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: colors.textPrimary,
      letterSpacing: 0.1,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: colors.textPrimary,
      height: 1.6,
      letterSpacing: 0.15,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: colors.textPrimary,
      height: 1.5,
      letterSpacing: 0.25,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: colors.textSecondary,
      height: 1.4,
      letterSpacing: 0.4,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: colors.primary,
      letterSpacing: 0.1,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: colors.textSecondary,
      letterSpacing: 0.5,
    ),
    labelSmall: TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w500,
      color: colors.textSecondary,
      letterSpacing: 0.5,
    ),
  );

  final bibleReaderTheme = BibleReaderTheme(
    verseNumberColor: colors.primary,
    verseSelectedBackground: colorScheme.primaryContainer.withValues(alpha: 0.35),
    verseHighlightDefault: const Color(0xFFFFD54F).withValues(alpha: 0.3),
    crossRefBadgeColor: isDark ? const Color(0xFF4DD0E1) : const Color(0xFF00838F),
    wordsOfChristColor: isDark ? const Color(0xFFFF8A80) : const Color(0xFFC62828),
    bookmarkPalette: colors.bookmarkColors,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: colors.brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colors.background,
    canvasColor: colors.background,
    cardColor: colors.cardBackground,
    dividerColor: colors.divider,
    textTheme: textTheme,
    extensions: [bibleReaderTheme],

    // Seamless backwards compatibility for unmigrated Cupertino widgets
    cupertinoOverrideTheme: buildCupertinoThemeData(colors),

    appBarTheme: AppBarTheme(
      backgroundColor: colors.background,
      foregroundColor: colors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: true,
      titleTextStyle: textTheme.titleMedium?.copyWith(
        fontSize: AppFontSize.navTitle,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: IconThemeData(color: colors.primary),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.navBarBackground,
      indicatorColor: colorScheme.primaryContainer,
      elevation: 0,
      height: 64,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: colors.primary, size: 24);
        }
        return IconThemeData(color: colors.navBarInactive, size: 24);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colors.primary,
          );
        }
        return TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          color: colors.navBarInactive,
        );
      }),
    ),

    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colors.surface,
      elevation: 0,
      indicatorColor: colorScheme.primaryContainer,
      selectedIconTheme: IconThemeData(color: colors.primary),
      unselectedIconTheme: IconThemeData(color: colors.navBarInactive),
      selectedLabelTextStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: colors.primary,
      ),
      unselectedLabelTextStyle: TextStyle(
        fontSize: 12,
        color: colors.navBarInactive,
      ),
    ),

    cardTheme: CardThemeData(
      color: colors.cardBackground,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colors.divider.withValues(alpha: 0.35),
          width: 0.8,
        ),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: textTheme.titleMedium?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      contentTextStyle: textTheme.bodyMedium,
    ),

    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      modalBackgroundColor: colors.surface,
      elevation: 4,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      showDragHandle: true,
      dragHandleColor: colors.divider,
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colorScheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.primary,
        side: BorderSide(color: colors.divider),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.divider.withValues(alpha: 0.5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.divider.withValues(alpha: 0.5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.primary, width: 1.5),
      ),
      hintStyle: TextStyle(color: colors.textSecondary, fontSize: 14),
    ),

    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colorScheme.onPrimary;
        return colors.textSecondary;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.primary;
        return colors.divider.withValues(alpha: 0.5);
      }),
    ),

    sliderTheme: SliderThemeData(
      activeTrackColor: colors.primary,
      thumbColor: colors.primary,
      inactiveTrackColor: colors.divider.withValues(alpha: 0.4),
      overlayColor: colors.primary.withValues(alpha: 0.12),
      trackHeight: 4,
    ),
  );
}

/// Retained for legacy Cupertino widgets during migration.
CupertinoThemeData buildCupertinoThemeData(AppThemeColors colors) {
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

import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/app_theme_type.dart';

class AppThemeColors {
  final Color primary;
  final Color secondary;
  final Color surface;
  final Color background;
  final Color cardBackground;
  final Color textPrimary;
  final Color textSecondary;
  final Color divider;
  final Color selection;
  final List<Color> bookmarkColors;
  final Color navBarBackground;
  final Color navBarActive;
  final Color navBarInactive;

  const AppThemeColors({
    required this.primary,
    required this.secondary,
    required this.surface,
    required this.background,
    required this.cardBackground,
    required this.textPrimary,
    required this.textSecondary,
    required this.divider,
    required this.selection,
    required this.bookmarkColors,
    required this.navBarBackground,
    required this.navBarActive,
    required this.navBarInactive,
  });

  Brightness get brightness =>
      background.computeLuminance() < 0.5 ? Brightness.dark : Brightness.light;

  static const _defaultBookmarkColors = [
    Color(0xFF007AFF), // Blue
    Color(0xFFFF3B30), // Red
    Color(0xFF34C759), // Green
    Color(0xFFFF9500), // Orange
    Color(0xFFAF52DE), // Purple
    Color(0xFF5AC8FA), // Teal
    Color(0xFFFF375F), // Pink
    Color(0xFFFFCC00), // Yellow
    Color(0xFF5856D6), // Indigo
    Color(0xFF00C7BE), // Mint
    Color(0xFFFF6B4A), // Coral
    Color(0xFFD28FFF), // Lavender
  ];
}

final Map<AppThemeType, AppThemeColors> kThemePresets = {
  AppThemeType.classicLight: AppThemeColors(
    primary: const Color(0xFF1C2E4A),
    secondary: const Color(0xFFD4AF37),
    surface: const Color(0xFFF5F3EE),
    background: const Color(0xFFFFFFFF),
    cardBackground: const Color(0xFFFFFFFF),
    textPrimary: const Color(0xFF141414),
    textSecondary: const Color(0xFF6A768A),
    divider: const Color(0xFFE0DDD6),
    selection: const Color(0xFF1C2E4A).withValues(alpha: 0.15),
    bookmarkColors: AppThemeColors._defaultBookmarkColors,
    navBarBackground: const Color(0xFFFFFFFF).withValues(alpha: 0.85),
    navBarActive: const Color(0xFF1C2E4A),
    navBarInactive: const Color(0xFF8E8E93),
  ),

  AppThemeType.classicDark: AppThemeColors(
    primary: const Color(0xFFAFC7F0),
    secondary: const Color(0xFFC9A34E),
    surface: const Color(0xFF1C1C1E),
    background: const Color(0xFF121212),
    cardBackground: const Color(0xFF1C1C1E),
    textPrimary: const Color(0xFFEDEDED),
    textSecondary: const Color(0xFF8F9BB0),
    divider: const Color(0xFF38383A),
    selection: const Color(0xFFAFC7F0).withValues(alpha: 0.2),
    bookmarkColors: AppThemeColors._defaultBookmarkColors,
    navBarBackground: const Color(0xFF1C1C1E).withValues(alpha: 0.85),
    navBarActive: const Color(0xFFAFC7F0),
    navBarInactive: const Color(0xFF8E8E93),
  ),

  AppThemeType.sepia: AppThemeColors(
    primary: const Color(0xFF8B6F47),
    secondary: const Color(0xFFC4956A),
    surface: const Color(0xFFF4EBD9),
    background: const Color(0xFFFBF3E0),
    cardBackground: const Color(0xFFF7F0DC),
    textPrimary: const Color(0xFF3E2C1A),
    textSecondary: const Color(0xFF8B7D6B),
    divider: const Color(0xFFE6DBC8),
    selection: const Color(0xFF8B6F47).withValues(alpha: 0.18),
    bookmarkColors: [
      const Color(0xFF8B6F47),
      const Color(0xFFC4956A),
      const Color(0xFF5C7A4D),
      const Color(0xFFA0522D),
      const Color(0xFF6B4F8B),
      const Color(0xFF4A7A8B),
    ],
    navBarBackground: const Color(0xFFF4EBD9).withValues(alpha: 0.88),
    navBarActive: const Color(0xFF8B6F47),
    navBarInactive: const Color(0xFFA89880),
  ),

  AppThemeType.parchment: AppThemeColors(
    primary: const Color(0xFF8B6914),
    secondary: const Color(0xFFB8860B),
    surface: const Color(0xFFF5E6C8),
    background: const Color(0xFFFFF8E7),
    cardBackground: const Color(0xFFFDF1D6),
    textPrimary: const Color(0xFF3B2F1A),
    textSecondary: const Color(0xFF7A6B4F),
    divider: const Color(0xFFE8DCC4),
    selection: const Color(0xFF8B6914).withValues(alpha: 0.2),
    bookmarkColors: [
      const Color(0xFF8B6914),
      const Color(0xFFB8860B),
      const Color(0xFF6B4E31),
      const Color(0xFFA0522D),
      const Color(0xFF5C4033),
      const Color(0xFF4A6B3A),
    ],
    navBarBackground: const Color(0xFFF5E6C8).withValues(alpha: 0.88),
    navBarActive: const Color(0xFF8B6914),
    navBarInactive: const Color(0xFF9A8B6F),
  ),

  AppThemeType.oceanBlue: AppThemeColors(
    primary: const Color(0xFF4A9BE8),
    secondary: const Color(0xFF40E0D0),
    surface: const Color(0xFF1A2636),
    background: const Color(0xFF0F1923),
    cardBackground: const Color(0xFF1D2A3D),
    textPrimary: const Color(0xFFE8F0F8),
    textSecondary: const Color(0xFF8FADBF),
    divider: const Color(0xFF2A3A4F),
    selection: const Color(0xFF4A9BE8).withValues(alpha: 0.25),
    bookmarkColors: [
      const Color(0xFF4A9BE8),
      const Color(0xFF40E0D0),
      const Color(0xFF6CC070),
      const Color(0xFFFF9F4A),
      const Color(0xFFAF6FE8),
      const Color(0xFFFF6B6B),
    ],
    navBarBackground: const Color(0xFF1A2636).withValues(alpha: 0.85),
    navBarActive: const Color(0xFF4A9BE8),
    navBarInactive: const Color(0xFF6B8A9F),
  ),

  AppThemeType.forest: AppThemeColors(
    primary: const Color(0xFF5C9E6B),
    secondary: const Color(0xFFA8D5A2),
    surface: const Color(0xFF1E2A1E),
    background: const Color(0xFF141C14),
    cardBackground: const Color(0xFF223022),
    textPrimary: const Color(0xFFE8F0E0),
    textSecondary: const Color(0xFF8FA88A),
    divider: const Color(0xFF2D3D2D),
    selection: const Color(0xFF5C9E6B).withValues(alpha: 0.25),
    bookmarkColors: [
      const Color(0xFF5C9E6B),
      const Color(0xFFA8D5A2),
      const Color(0xFF7CB342),
      const Color(0xFFE8A040),
      const Color(0xFF8D6E63),
      const Color(0xFF4DB6AC),
    ],
    navBarBackground: const Color(0xFF1E2A1E).withValues(alpha: 0.85),
    navBarActive: const Color(0xFF5C9E6B),
    navBarInactive: const Color(0xFF6A8F6A),
  ),

  AppThemeType.royalPurple: AppThemeColors(
    primary: const Color(0xFFC9A84C),
    secondary: const Color(0xFFD4AF37),
    surface: const Color(0xFF2A1F3D),
    background: const Color(0xFF1C1428),
    cardBackground: const Color(0xFF2F2342),
    textPrimary: const Color(0xFFF0E8F8),
    textSecondary: const Color(0xFFB0A0C8),
    divider: const Color(0xFF3A2D50),
    selection: const Color(0xFFC9A84C).withValues(alpha: 0.2),
    bookmarkColors: [
      const Color(0xFFC9A84C),
      const Color(0xFFD4AF37),
      const Color(0xFF9C6BD9),
      const Color(0xFFE86B6B),
      const Color(0xFF6BB5E8),
      const Color(0xFFE8A040),
    ],
    navBarBackground: const Color(0xFF2A1F3D).withValues(alpha: 0.85),
    navBarActive: const Color(0xFFC9A84C),
    navBarInactive: const Color(0xFF8A78A0),
  ),

  AppThemeType.midnightNavy: AppThemeColors(
    primary: const Color(0xFF7EB8F0),
    secondary: const Color(0xFF4A90D9),
    surface: const Color(0xFF151F30),
    background: const Color(0xFF0E1624),
    cardBackground: const Color(0xFF192539),
    textPrimary: const Color(0xFFE0EAF5),
    textSecondary: const Color(0xFF8AA3C0),
    divider: const Color(0xFF25354A),
    selection: const Color(0xFF7EB8F0).withValues(alpha: 0.2),
    bookmarkColors: [
      const Color(0xFF7EB8F0),
      const Color(0xFF4A90D9),
      const Color(0xFF6BBF6B),
      const Color(0xFFE8A040),
      const Color(0xFFAF6FE8),
      const Color(0xFFE86B6B),
    ],
    navBarBackground: const Color(0xFF151F30).withValues(alpha: 0.88),
    navBarActive: const Color(0xFF7EB8F0),
    navBarInactive: const Color(0xFF6A85A0),
  ),

  AppThemeType.burgundy: AppThemeColors(
    primary: const Color(0xFFD4A860),
    secondary: const Color(0xFFC9A84C),
    surface: const Color(0xFF2A1418),
    background: const Color(0xFF1F0E12),
    cardBackground: const Color(0xFF30181D),
    textPrimary: const Color(0xFFF0E6DE),
    textSecondary: const Color(0xFFB0988E),
    divider: const Color(0xFF3D2026),
    selection: const Color(0xFFD4A860).withValues(alpha: 0.2),
    bookmarkColors: [
      const Color(0xFFD4A860),
      const Color(0xFFC9A84C),
      const Color(0xFFA0606B),
      const Color(0xFFE8A040),
      const Color(0xFF8B6050),
      const Color(0xFF6B9090),
    ],
    navBarBackground: const Color(0xFF2A1418).withValues(alpha: 0.88),
    navBarActive: const Color(0xFFD4A860),
    navBarInactive: const Color(0xFF8A7068),
  ),

  AppThemeType.slateMinimal: AppThemeColors(
    primary: const Color(0xFF5A6A7A),
    secondary: const Color(0xFF8A9AA8),
    surface: const Color(0xFFF0F0F2),
    background: const Color(0xFFF8F8FA),
    cardBackground: const Color(0xFFFFFFFF),
    textPrimary: const Color(0xFF1A1A2E),
    textSecondary: const Color(0xFF7A8A92),
    divider: const Color(0xFFE2E2E6),
    selection: const Color(0xFF5A6A7A).withValues(alpha: 0.15),
    bookmarkColors: [
      const Color(0xFF5A6A7A),
      const Color(0xFF8A9AA8),
      const Color(0xFF6BA06B),
      const Color(0xFFD4905A),
      const Color(0xFF8B6BA0),
      const Color(0xFF5A90A0),
    ],
    navBarBackground: const Color(0xFFFFFFFF).withValues(alpha: 0.85),
    navBarActive: const Color(0xFF5A6A7A),
    navBarInactive: const Color(0xFF8E8E93),
  ),

  AppThemeType.desertSand: AppThemeColors(
    primary: const Color(0xFFC4956A),
    secondary: const Color(0xFFD4A860),
    surface: const Color(0xFFF0E4D0),
    background: const Color(0xFFFFF5E6),
    cardBackground: const Color(0xFFF8EFDA),
    textPrimary: const Color(0xFF3B2E22),
    textSecondary: const Color(0xFF8A7A6A),
    divider: const Color(0xFFE6D8C4),
    selection: const Color(0xFFC4956A).withValues(alpha: 0.2),
    bookmarkColors: [
      const Color(0xFFC4956A),
      const Color(0xFFD4A860),
      const Color(0xFF6B8A5A),
      const Color(0xFFC07040),
      const Color(0xFF8B7A5A),
      const Color(0xFF5A8A8A),
    ],
    navBarBackground: const Color(0xFFF0E4D0).withValues(alpha: 0.88),
    navBarActive: const Color(0xFFC4956A),
    navBarInactive: const Color(0xFF9A8E7A),
  ),
};

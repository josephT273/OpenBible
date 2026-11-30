import 'package:flutter/material.dart';

enum AppThemeType {
  classicLight,
  classicDark,
  sepia,
  parchment,
  oceanBlue,
  forest,
  royalPurple,
  midnightNavy,
  burgundy,
  slateMinimal,
  desertSand;

  String get displayName {
    switch (this) {
      case classicLight:
        return 'Classic Light';
      case classicDark:
        return 'Classic Dark';
      case sepia:
        return 'Sepia Reader';
      case parchment:
        return 'Parchment';
      case oceanBlue:
        return 'Ocean Blue';
      case forest:
        return 'Forest';
      case royalPurple:
        return 'Royal Purple';
      case midnightNavy:
        return 'Midnight Navy';
      case burgundy:
        return 'Burgundy';
      case slateMinimal:
        return 'Slate Minimal';
      case desertSand:
        return 'Desert Sand';
    }
  }

  String get previewSubtitle {
    switch (this) {
      case classicLight:
        return 'Traditional Bible paper';
      case classicDark:
        return 'Premium AMOLED reading';
      case sepia:
        return 'Old printed books';
      case parchment:
        return 'Ancient manuscripts';
      case oceanBlue:
        return 'Calm water';
      case forest:
        return 'Nature';
      case royalPurple:
        return 'Premium Bible covers';
      case midnightNavy:
        return 'Night study';
      case burgundy:
        return 'Luxury leather Bible';
      case slateMinimal:
        return 'Modern productivity';
      case desertSand:
        return 'Biblical landscapes';
    }
  }

  IconData get icon {
    switch (this) {
      case classicLight:
        return Icons.wb_sunny_rounded;
      case classicDark:
        return Icons.nightlight_round;
      case sepia:
        return Icons.menu_book_rounded;
      case parchment:
        return Icons.description_rounded;
      case oceanBlue:
        return Icons.water_drop_rounded;
      case forest:
        return Icons.forest_rounded;
      case royalPurple:
        return Icons.star_rounded;
      case midnightNavy:
        return Icons.bedtime_rounded;
      case burgundy:
        return Icons.favorite_rounded;
      case slateMinimal:
        return Icons.auto_stories_rounded;
      case desertSand:
        return Icons.local_fire_department_rounded;
    }
  }

  Brightness get brightness {
    switch (this) {
      case classicLight:
      case sepia:
      case parchment:
      case slateMinimal:
      case desertSand:
        return Brightness.light;
      case classicDark:
      case oceanBlue:
      case forest:
      case royalPurple:
      case midnightNavy:
      case burgundy:
        return Brightness.dark;
    }
  }

  String get settingKey => 'appTheme';
  String get hiveKey => settingKey;
}

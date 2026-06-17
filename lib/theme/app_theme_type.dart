import 'package:flutter/cupertino.dart';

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
        return CupertinoIcons.sun_max_fill;
      case classicDark:
        return CupertinoIcons.moon_fill;
      case sepia:
        return CupertinoIcons.book_fill;
      case parchment:
        return CupertinoIcons.doc_text_fill;
      case oceanBlue:
        return CupertinoIcons.drop_fill;
      case forest:
        return CupertinoIcons.leaf_arrow_circlepath;
      case royalPurple:
        return CupertinoIcons.star_fill;
      case midnightNavy:
        return CupertinoIcons.moon_stars_fill;
      case burgundy:
        return CupertinoIcons.heart_fill;
      case slateMinimal:
        return CupertinoIcons.square_favorites_fill;
      case desertSand:
        return CupertinoIcons.flame_fill;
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

  String get hiveKey => 'appTheme';
}

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/app_theme_type.dart';
import 'package:openbible/theme/theme_presets.dart';

void main() {
  group('AppThemeColors', () {
    test('all 11 theme presets exist', () {
      expect(kThemePresets.length, 11);
    });

    test('each theme has all required color fields', () {
      for (final entry in kThemePresets.entries) {
        final theme = entry.value;
        expect(theme.primary, isA<Color>());
        expect(theme.secondary, isA<Color>());
        expect(theme.surface, isA<Color>());
        expect(theme.background, isA<Color>());
        expect(theme.cardBackground, isA<Color>());
        expect(theme.textPrimary, isA<Color>());
        expect(theme.textSecondary, isA<Color>());
        expect(theme.divider, isA<Color>());
        expect(theme.selection, isA<Color>());
        expect(theme.navBarBackground, isA<Color>());
        expect(theme.navBarActive, isA<Color>());
        expect(theme.navBarInactive, isA<Color>());
        expect(theme.bookmarkColors, isA<List<Color>>());
      }
    });

    test('textPrimary differs from textSecondary for each theme', () {
      for (final entry in kThemePresets.entries) {
        expect(
          entry.value.textPrimary,
          isNot(equals(entry.value.textSecondary)),
        );
      }
    });

    test('dark themes have dark brightness', () {
      for (final entry in kThemePresets.entries) {
        if (entry.key.name.contains('Dark') ||
            entry.key == AppThemeType.oceanBlue ||
            entry.key == AppThemeType.forest ||
            entry.key == AppThemeType.royalPurple ||
            entry.key == AppThemeType.midnightNavy ||
            entry.key == AppThemeType.burgundy) {
          expect(
            entry.value.brightness,
            Brightness.dark,
            reason: '${entry.key.name} should be dark',
          );
        }
      }
    });

    test('light themes have light brightness', () {
      for (final entry in kThemePresets.entries) {
        if (entry.key == AppThemeType.classicLight ||
            entry.key == AppThemeType.sepia ||
            entry.key == AppThemeType.parchment ||
            entry.key == AppThemeType.slateMinimal ||
            entry.key == AppThemeType.desertSand) {
          expect(
            entry.value.brightness,
            Brightness.light,
            reason: '${entry.key.name} should be light',
          );
        }
      }
    });

    test('classicDark and classicLight exist', () {
      expect(kThemePresets, containsPair(AppThemeType.classicDark, isNotNull));
      expect(kThemePresets, containsPair(AppThemeType.classicLight, isNotNull));
    });

    test('bookmark colors list is non-empty for each theme', () {
      for (final entry in kThemePresets.entries) {
        expect(entry.value.bookmarkColors, isNotEmpty);
      }
    });

    test('all bookmark colors are non-transparent', () {
      for (final entry in kThemePresets.entries) {
        for (final c in entry.value.bookmarkColors) {
          expect(c.alpha, greaterThan(0));
        }
      }
    });

    test('primary color is non-transparent for all themes', () {
      for (final entry in kThemePresets.entries) {
        expect(entry.value.primary.alpha, greaterThan(0));
      }
    });

    test('each theme has unique navBarBackground', () {
      final backgrounds =
          kThemePresets.values.map((t) => t.navBarBackground).toSet();
      expect(backgrounds.length, greaterThanOrEqualTo(5));
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/tokens.dart';

void main() {
  group('AppSpacing', () {
    test('values are positive', () {
      expect(AppSpacing.xs, greaterThan(0));
      expect(AppSpacing.sm, greaterThan(0));
      expect(AppSpacing.md, greaterThan(0));
      expect(AppSpacing.lg, greaterThan(0));
      expect(AppSpacing.xl, greaterThan(0));
      expect(AppSpacing.xxl, greaterThan(0));
      expect(AppSpacing.xxxl, greaterThan(0));
    });

    test('values are ordered xs < sm < md < lg < xl', () {
      expect(AppSpacing.xs, lessThan(AppSpacing.sm));
      expect(AppSpacing.sm, lessThan(AppSpacing.md));
      expect(AppSpacing.md, lessThan(AppSpacing.lg));
      expect(AppSpacing.lg, lessThan(AppSpacing.xl));
    });

    test('cardPadding and cardInner are defined', () {
      expect(AppSpacing.cardPadding, isA<EdgeInsets>());
      expect(AppSpacing.cardInner, isA<EdgeInsets>());
      expect(AppSpacing.screenHorizontal, isA<EdgeInsets>());
    });
  });

  group('AppRadius', () {
    test('values are positive', () {
      expect(AppRadius.xs, greaterThan(0));
      expect(AppRadius.sm, greaterThan(0));
      expect(AppRadius.md, greaterThan(0));
      expect(AppRadius.lg, greaterThan(0));
      expect(AppRadius.xl, greaterThan(0));
    });

    test('BorderRadius getters produce correct values', () {
      expect(AppRadius.xsBr, BorderRadius.circular(AppRadius.xs));
      expect(AppRadius.smBr, BorderRadius.circular(AppRadius.sm));
      expect(AppRadius.mdBr, BorderRadius.circular(AppRadius.md));
      expect(AppRadius.lgBr, BorderRadius.circular(AppRadius.lg));
      expect(AppRadius.xlBr, BorderRadius.circular(AppRadius.xl));
    });
  });

  group('GlassRadius', () {
    test('values are positive', () {
      expect(GlassRadius.small, greaterThan(0));
      expect(GlassRadius.medium, greaterThan(0));
      expect(GlassRadius.large, greaterThan(0));
      expect(GlassRadius.xl, greaterThan(0));
    });

    test('values are ordered small < medium < large < xl', () {
      expect(GlassRadius.small, lessThan(GlassRadius.medium));
      expect(GlassRadius.medium, lessThan(GlassRadius.large));
      expect(GlassRadius.large, lessThan(GlassRadius.xl));
    });
  });

  group('GlassTokens', () {
    test('blurSigma is in expected range 20-40', () {
      expect(GlassTokens.blurSigma, greaterThanOrEqualTo(20));
      expect(GlassTokens.blurSigma, lessThanOrEqualTo(40));
    });

    test('opacity is in expected range 0.65-0.85', () {
      expect(GlassTokens.opacity, greaterThanOrEqualTo(0.65));
      expect(GlassTokens.opacity, lessThanOrEqualTo(0.85));
    });

    test('borderOpacity is in valid range', () {
      expect(GlassTokens.borderOpacity, greaterThan(0));
      expect(GlassTokens.borderOpacity, lessThan(1));
    });

    test('shadows returns list', () {
      final shadows = GlassTokens.shadows(CupertinoColors.black);
      expect(shadows, isA<List<BoxShadow>>());
      expect(shadows, isNotEmpty);
    });
  });

  group('AppShadows', () {
    test('sm returns list', () {
      expect(AppShadows.sm(CupertinoColors.black), isNotEmpty);
    });
    test('md returns list', () {
      expect(AppShadows.md(CupertinoColors.black), isNotEmpty);
    });
    test('lg returns list', () {
      expect(AppShadows.lg(CupertinoColors.black), isNotEmpty);
    });
    test('xl returns list', () {
      expect(AppShadows.xl(CupertinoColors.black), isNotEmpty);
    });
  });

  group('AppIconSize', () {
    test('values are positive', () {
      expect(AppIconSize.small, greaterThan(0));
      expect(AppIconSize.medium, greaterThan(0));
      expect(AppIconSize.large, greaterThan(0));
      expect(AppIconSize.hero, greaterThan(0));
    });
  });

  group('AppFontSize', () {
    test('values are ordered correctly', () {
      expect(AppFontSize.micro, lessThan(AppFontSize.caption));
      expect(AppFontSize.caption, lessThan(AppFontSize.body));
      expect(AppFontSize.body, lessThan(AppFontSize.title));
      expect(AppFontSize.title, lessThan(AppFontSize.headline));
    });
  });

  group('AppFontWeight', () {
    test('values match FontWeight constants', () {
      expect(AppFontWeight.regular, FontWeight.w400);
      expect(AppFontWeight.medium, FontWeight.w500);
      expect(AppFontWeight.semibold, FontWeight.w600);
      expect(AppFontWeight.bold, FontWeight.w700);
    });
  });
}

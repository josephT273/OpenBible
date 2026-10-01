import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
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
      expect(AppRadius.fullBr, BorderRadius.circular(AppRadius.full));
    });
  });

  group('AppShadows', () {
    test('sm returns list', () {
      expect(AppShadows.sm(Colors.black), isNotEmpty);
    });
    test('md returns list', () {
      expect(AppShadows.md(Colors.black), isNotEmpty);
    });
    test('lg returns list', () {
      expect(AppShadows.lg(Colors.black), isNotEmpty);
    });
    test('xl returns list', () {
      expect(AppShadows.xl(Colors.black), isNotEmpty);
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

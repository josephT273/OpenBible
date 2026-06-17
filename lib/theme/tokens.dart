import 'package:flutter/cupertino.dart';

// ─── Spacing Scale ──────────────────────────────────────────────────────────
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;

  // Edge insets for common use cases
  static const EdgeInsets screenHorizontal = EdgeInsets.symmetric(horizontal: lg);
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets cardInner = EdgeInsets.all(md);
}

// ─── Border Radius Scale ────────────────────────────────────────────────────
class AppRadius {
  AppRadius._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 999;

  static BorderRadius get xsBr => BorderRadius.circular(xs);
  static BorderRadius get smBr => BorderRadius.circular(sm);
  static BorderRadius get mdBr => BorderRadius.circular(md);
  static BorderRadius get lgBr => BorderRadius.circular(lg);
  static BorderRadius get xlBr => BorderRadius.circular(xl);
}

// ─── Glassmorphism Design Tokens ────────────────────────────────────────────
class GlassRadius {
  GlassRadius._();

  static const double small = 12;
  static const double medium = 16;
  static const double large = 24;
  static const double xl = 32;

  static BorderRadius get smallBr => BorderRadius.circular(small);
  static BorderRadius get mediumBr => BorderRadius.circular(medium);
  static BorderRadius get largeBr => BorderRadius.circular(large);
  static BorderRadius get xlBr => BorderRadius.circular(xl);
}

class GlassTokens {
  GlassTokens._();

  // Glass Surface Specifications
  static const double blurSigma = 25.0; // range 20-40
  static const double opacity = 0.70; // range 0.65-0.85
  static const double borderOpacity = 0.15;
  static const double shadowOpacity = 0.12;

  // Glass shadows
  static List<BoxShadow> shadows(Color? baseColor) {
    return [
      BoxShadow(
        color: (baseColor ?? CupertinoColors.black).withValues(alpha: shadowOpacity),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ];
  }
}


// ─── Shadow / Elevation ─────────────────────────────────────────────────────
class AppShadows {
  AppShadows._();

  static List<BoxShadow> sm(Color? color) => [
    BoxShadow(
      color: (color ?? CupertinoColors.black).withValues(alpha: 0.08),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> md(Color? color) => [
    BoxShadow(
      color: (color ?? CupertinoColors.black).withValues(alpha: 0.1),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> lg(Color? color) => [
    BoxShadow(
      color: (color ?? CupertinoColors.black).withValues(alpha: 0.15),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> xl(Color? color) => [
    BoxShadow(
      color: (color ?? CupertinoColors.black).withValues(alpha: 0.2),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];
}

// ─── Icon Size Tiers ────────────────────────────────────────────────────────
class AppIconSize {
  AppIconSize._();

  static const double small = 14;
  static const double medium = 20;
  static const double large = 24;
  static const double hero = 48;
}

// ─── Typography Scale ────────────────────────────────────────────────────────
class AppFontSize {
  AppFontSize._();

  static const double micro = 10;
  static const double caption = 12;
  static const double body = 15;
  static const double bodyLarge = 16;
  static const double title = 17;
  static const double headline = 20;
  static const double navTitle = 18;
}

class AppFontWeight {
  AppFontWeight._();

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semibold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
}

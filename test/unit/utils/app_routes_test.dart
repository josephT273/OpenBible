import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/utils/app_routes.dart';

void main() {
  group('AppRoutes constants', () {
    test('splash route is correct', () {
      expect(AppRoutes.splash, '/splash');
    });

    test('home route is correct', () {
      expect(AppRoutes.home, '/');
    });

    test('books route is correct', () {
      expect(AppRoutes.books, '/books');
    });

    test('manager route is correct', () {
      expect(AppRoutes.manager, '/manager');
    });

    test('split route is correct', () {
      expect(AppRoutes.split, '/split');
    });

    test('readingPlans route is correct', () {
      expect(AppRoutes.readingPlans, '/reading-plans');
    });

    test('readingPlanNew route is correct', () {
      expect(AppRoutes.readingPlanNew, '/reading-plans/new');
    });

    test('readingPlanDetail route is correct', () {
      expect(AppRoutes.readingPlanDetail, '/reading-plans/detail');
    });

    test('bookmarks route is correct', () {
      expect(AppRoutes.bookmarks, '/bookmarks');
    });

    test('verseComparison route is correct', () {
      expect(AppRoutes.verseComparison, '/verse-comparison');
    });

    test('noteEdit route is correct', () {
      expect(AppRoutes.noteEdit, '/notes/edit');
    });

    test('feedback route is correct', () {
      expect(AppRoutes.feedback, '/feedback');
    });

    test('shareImage route is correct', () {
      expect(AppRoutes.shareImage, '/share-image');
    });

    test('dailyVerse route is correct', () {
      expect(AppRoutes.dailyVerse, '/daily-verse');
    });

    test('themeGallery route is correct', () {
      expect(AppRoutes.themeGallery, '/theme-gallery');
    });
  });

  group('onGenerateRoute', () {
    test('splash returns SplashScreen route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/splash'),
      );
      expect(route, isA<CupertinoPageRoute>());
    });

    test('home returns HomePage route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/'),
      );
      expect(route, isA<CupertinoPageRoute>());
    });

    test('default returns HomePage for unknown route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/unknown'),
      );
      expect(route, isA<CupertinoPageRoute>());
    });

    test('manager returns BibleManagerScreen route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/manager'),
      );
      expect(route, isA<CupertinoPageRoute>());
    });

    test('books returns ChooseBookScreen route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/books'),
      );
      expect(route, isA<CupertinoPageRoute>());
    });

    test('readingPlans returns ReadingPlanDashboard route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/reading-plans'),
      );
      expect(route, isA<CupertinoPageRoute>());
    });

    test('bookmarks returns BookmarksScreen route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/bookmarks'),
      );
      expect(route, isA<CupertinoPageRoute>());
    });

    test('feedback returns FeedbackScreen route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/feedback'),
      );
      expect(route, isA<CupertinoPageRoute>());
    });

    test('themeGallery returns ThemeGalleryScreen route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/theme-gallery'),
      );
      expect(route, isA<CupertinoPageRoute>());
    });
  });
}

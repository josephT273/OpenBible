import 'package:flutter/material.dart';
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

    test('shareImage route is correct', () {
      expect(AppRoutes.shareImage, '/share-image');
    });

    test('dailyVerse route is correct', () {
      expect(AppRoutes.dailyVerse, '/daily-verse');
    });

    test('themeGallery route is correct', () {
      expect(AppRoutes.themeGallery, '/theme-gallery');
    });

    test('fontSettings route is correct', () {
      expect(AppRoutes.fontSettings, '/settings/fonts');
    });

    test('resourcesHub route is correct', () {
      expect(AppRoutes.resourcesHub, '/resources');
    });

    test('about route is correct', () {
      expect(AppRoutes.about, '/about');
    });

    test('backup route is correct', () {
      expect(AppRoutes.backup, '/backup');
    });
  });

  group('onGenerateRoute', () {
    test('splash returns SplashScreen route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/splash'),
      );
      expect(route, isA<MaterialPageRoute>());
    });

    test('home returns HomePage route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/'),
      );
      expect(route, isA<MaterialPageRoute>());
    });

    test('default returns HomePage for unknown route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/unknown'),
      );
      expect(route, isA<MaterialPageRoute>());
    });

    test('manager returns BibleManagerScreen route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/manager'),
      );
      expect(route, isA<MaterialPageRoute>());
    });

    test('books returns ChooseBookScreen route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/books'),
      );
      expect(route, isA<MaterialPageRoute>());
    });

    test('readingPlans returns ReadingPlanDashboard route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/reading-plans'),
      );
      expect(route, isA<MaterialPageRoute>());
    });

    test('bookmarks returns BookmarksScreen route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/bookmarks'),
      );
      expect(route, isA<MaterialPageRoute>());
    });

    test('themeGallery returns ThemeGalleryScreen route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/theme-gallery'),
      );
      expect(route, isA<MaterialPageRoute>());
    });

    test('fontSettings returns FontSettingsScreen route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/settings/fonts'),
      );
      expect(route, isA<MaterialPageRoute>());
    });

    test('resourcesHub returns BibleResourcesScreen route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/resources'),
      );
      expect(route, isA<MaterialPageRoute>());
    });

    test('about returns AboutScreen route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/about'),
      );
      expect(route, isA<MaterialPageRoute>());
    });

    test('backup returns BackupAndStorageScreen route', () {
      final route = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/backup'),
      );
      expect(route, isA<MaterialPageRoute>());
    });
  });
}

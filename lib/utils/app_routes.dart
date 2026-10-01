import 'package:flutter/material.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/pages/about_screen.dart';
import 'package:openbible/pages/backup_and_storage_screen.dart';
import 'package:openbible/pages/bible_resources_screen.dart';
import 'package:openbible/pages/bookmarks_screen.dart';
import 'package:openbible/pages/choose_book_screen.dart';
import 'package:openbible/pages/commentary_page.dart';
import 'package:openbible/pages/font_settings_screen.dart';
import 'package:openbible/pages/notification_settings_page.dart';
import 'package:openbible/pages/note_edit_screen.dart';
import 'package:openbible/pages/reading_plan_dashboard.dart';
import 'package:openbible/pages/reading_plan_detail_screen.dart';
import 'package:openbible/pages/reading_plan_setup_screen.dart';
import 'package:openbible/pages/share_image_screen.dart';
import 'package:openbible/pages/splash_screen.dart';
import 'package:openbible/pages/strong_detail_page.dart';
import 'package:openbible/pages/theme_gallery_screen.dart';
import 'package:openbible/pages/verse_comparison_screen.dart';
import 'package:openbible/widgets/daily_verse_widget.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String home = '/';
  static const String books = '/books';
  static const String manager = '/manager';
  static const String split = '/split';
  static const String setting = "/settings";

  static const String readingPlans = '/reading-plans';
  static const String readingPlanNew = '/reading-plans/new';
  static const String readingPlanDetail = '/reading-plans/detail';

  static const String bookmarks = '/bookmarks';
  static const String verseComparison = '/verse-comparison';
  static const String noteEdit = '/notes/edit';
  static const String shareImage = '/share-image';
  static const String dailyVerse = '/daily-verse';
  static const String strongDetail = '/strong-detail';
  static const String commentary = '/commentary';
  static const String lectionary = '/lectionary';
  static const String themeGallery = '/theme-gallery';
  static const String studyResources = '/study-resources';
  static const String notificationSettings = '/notifications';
  static const String fontSettings = '/settings/fonts';
  static const String resourcesHub = '/resources';
  static const String about = '/about';
  static const String backup = '/backup';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case books:
        return MaterialPageRoute(builder: (_) => const ChooseBookScreen());
      case manager:
        return MaterialPageRoute(
          builder: (_) => const BibleResourcesScreen(initialTab: 0),
        );
      case readingPlans:
        return MaterialPageRoute(builder: (_) => const ReadingPlanDashboard());
      case readingPlanNew:
        final args = settings.arguments as Map<String, dynamic>?;
        final planJson = args?['plan'] as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ReadingPlanSetupScreen(
            existingPlan: planJson != null
                ? ReadingPlan.fromJson(planJson)
                : null,
          ),
        );
      case readingPlanDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        final planJson = args?['plan'] as Map<String, dynamic>?;
        if (planJson == null) {
          return MaterialPageRoute(
            builder: (_) => const ReadingPlanDashboard(),
          );
        }
        return MaterialPageRoute(
          builder: (_) =>
              ReadingPlanDetailScreen(plan: ReadingPlan.fromJson(planJson)),
        );
      case bookmarks:
        return MaterialPageRoute(builder: (_) => const BookmarksScreen());
      case verseComparison:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => VerseComparisonScreen(
            bookName: args?['bookName'] as String,
            bookId: args?['bookId'] as int,
            chapter: args?['chapter'] as int,
            verseNumber: args?['verseNumber'] as String,
          ),
        );
      case noteEdit:
        final args = settings.arguments as Map<String, dynamic>?;
        final noteJson = args?['note'] as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => NoteEditScreen(
            note: noteJson != null ? Note.fromJson(noteJson) : null,
          ),
        );
      case shareImage:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ShareImageScreen(
            verseText: args?['text'] as String? ?? '',
            verseReference: args?['reference'] as String? ?? '',
            book: args?['book'] as String? ?? '',
            chapter: args?['chapter'] as int? ?? 1,
          ),
        );
      case dailyVerse:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => DailyVerseDetailPage(
            verse: args?['verse'] as Map<String, dynamic>,
          ),
        );
      case strongDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        final strongsId = args?['strongsId'] as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => StrongDetailPage(strongsId: strongsId),
        );
      case commentary:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => CommentaryPage(
            bookId: args?['bookId'] as int? ?? 0,
            chapter: args?['chapter'] as int? ?? 1,
            verse: args?['verse'] as int? ?? 1,
            verseReference: args?['verseReference'] as String? ?? '',
          ),
        );
      case lectionary:
        return MaterialPageRoute(
          builder: (_) => const BibleResourcesScreen(initialTab: 1),
        );
      case themeGallery:
        return MaterialPageRoute(builder: (_) => const ThemeGalleryScreen());
      case studyResources:
        return MaterialPageRoute(
          builder: (_) => const BibleResourcesScreen(initialTab: 2),
        );
      case fontSettings:
        return MaterialPageRoute(
          builder: (_) => const FontSettingsScreen(),
        );
      case resourcesHub:
        final args = settings.arguments as Map<String, dynamic>?;
        final initialTab = args?['tab'] as int? ?? 0;
        return MaterialPageRoute(
          builder: (_) => BibleResourcesScreen(initialTab: initialTab),
        );
      case notificationSettings:
        return MaterialPageRoute(
          builder: (_) => const NotificationSettingsPage(),
        );
      case about:
        return MaterialPageRoute(
          builder: (_) => const AboutScreen(),
        );
      case backup:
        return MaterialPageRoute(
          builder: (_) => const BackupAndStorageScreen(),
        );
      default:
        return MaterialPageRoute(builder: (_) => const HomePage());
    }
  }
}

import 'package:flutter/cupertino.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/pages/bible_manager_screen.dart';
import 'package:openbible/pages/bookmarks_screen.dart';
import 'package:openbible/pages/choose_book_screen.dart';
import 'package:openbible/pages/commentary_page.dart';
import 'package:openbible/pages/cross_reference_page.dart';
import 'package:openbible/pages/feedback_screen.dart';
import 'package:openbible/pages/lectionary_page.dart';
import 'package:openbible/pages/notification_settings_page.dart';
import 'package:openbible/pages/note_edit_screen.dart';
import 'package:openbible/pages/reading_plan_dashboard.dart';
import 'package:openbible/pages/reading_plan_detail_screen.dart';
import 'package:openbible/pages/reading_plan_setup_screen.dart';
import 'package:openbible/pages/share_image_screen.dart';
import 'package:openbible/pages/splash_screen.dart';
import 'package:openbible/pages/split_screen.dart';
import 'package:openbible/pages/strong_detail_page.dart';
import 'package:openbible/pages/theme_gallery_screen.dart';
import 'package:openbible/pages/verse_comparison_screen.dart';
import 'package:openbible/screens/study_resources_screen.dart';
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
  static const String feedback = '/feedback';
  static const String shareImage = '/share-image';
  static const String dailyVerse = '/daily-verse';
  static const String strongDetail = '/strong-detail';
  static const String crossReference = '/cross-reference';
  static const String commentary = '/commentary';
  static const String lectionary = '/lectionary';
  static const String themeGallery = '/theme-gallery';
  static const String studyResources = '/study-resources';
  static const String notificationSettings = '/notifications';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return CupertinoPageRoute(builder: (_) => const SplashScreen());
      case home:
        return CupertinoPageRoute(builder: (_) => const HomePage());
      case books:
        return CupertinoPageRoute(builder: (_) => const ChooseBookScreen());
      case manager:
        return CupertinoPageRoute(builder: (_) => const BibleManagerScreen());
      case split:
        final args = settings.arguments as Map?;
        return CupertinoPageRoute(
          builder: (_) => SplitScreenReader(
            initialBook: args?['bookId'] as int?,
            initialChapter: args?['chapter'] as int?,
          ),
        );
      case readingPlans:
        return CupertinoPageRoute(builder: (_) => const ReadingPlanDashboard());
      case readingPlanNew:
        final args = settings.arguments as Map<String, dynamic>?;
        final planJson = args?['plan'] as Map<String, dynamic>?;
        return CupertinoPageRoute(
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
          return CupertinoPageRoute(
            builder: (_) => const ReadingPlanDashboard(),
          );
        }
        return CupertinoPageRoute(
          builder: (_) =>
              ReadingPlanDetailScreen(plan: ReadingPlan.fromJson(planJson)),
        );
      case bookmarks:
        return CupertinoPageRoute(builder: (_) => const BookmarksScreen());
      case verseComparison:
        final args = settings.arguments as Map<String, dynamic>?;
        return CupertinoPageRoute(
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
        return CupertinoPageRoute(
          builder: (_) => NoteEditScreen(
            note: noteJson != null ? Note.fromJson(noteJson) : null,
          ),
        );
      case feedback:
        return CupertinoPageRoute(builder: (_) => const FeedbackScreen());
      case shareImage:
        final args = settings.arguments as Map<String, dynamic>?;
        return CupertinoPageRoute(
          builder: (_) => ShareImageScreen(
            verseText: args?['text'] as String? ?? '',
            verseReference: args?['reference'] as String? ?? '',
            book: args?['book'] as String? ?? '',
            chapter: args?['chapter'] as int? ?? 1,
          ),
        );
      case dailyVerse:
        final args = settings.arguments as Map<String, dynamic>?;
        return CupertinoPageRoute(
          builder: (_) => DailyVerseDetailPage(
            verse: args?['verse'] as Map<String, dynamic>,
          ),
        );
      case strongDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        final strongsId = args?['strongsId'] as String? ?? '';
        return CupertinoPageRoute(
          builder: (_) => StrongDetailPage(strongsId: strongsId),
        );
      case crossReference:
        final args = settings.arguments as Map<String, dynamic>?;
        return CupertinoPageRoute(
          builder: (_) => CrossReferencePage(
            bookId: args?['bookId'] as int? ?? 0,
            chapter: args?['chapter'] as int? ?? 1,
            verse: args?['verse'] as int? ?? 1,
            verseReference: args?['verseReference'] as String? ?? '',
          ),
        );
      case commentary:
        final args = settings.arguments as Map<String, dynamic>?;
        return CupertinoPageRoute(
          builder: (_) => CommentaryPage(
            bookId: args?['bookId'] as int? ?? 0,
            chapter: args?['chapter'] as int? ?? 1,
            verse: args?['verse'] as int? ?? 1,
            verseReference: args?['verseReference'] as String? ?? '',
          ),
        );
      case lectionary:
        return CupertinoPageRoute(builder: (_) => const LectionaryPage());
      case themeGallery:
        return CupertinoPageRoute(builder: (_) => const ThemeGalleryScreen());
      case studyResources:
        return CupertinoPageRoute(builder: (_) => const StudyResourcesScreen());
      case notificationSettings:
        return CupertinoPageRoute(
          builder: (_) => const NotificationSettingsPage(),
        );
      default:
        return CupertinoPageRoute(builder: (_) => const HomePage());
    }
  }
}

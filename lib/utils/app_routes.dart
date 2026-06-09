import 'package:flutter/cupertino.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/pages/bible_manager_screen.dart';
import 'package:openbible/pages/choose_book_screen.dart';
import 'package:openbible/pages/reading_plan_dashboard.dart';
import 'package:openbible/pages/reading_plan_detail_screen.dart';
import 'package:openbible/pages/reading_plan_setup_screen.dart';
import 'package:openbible/pages/splash_screen.dart';
import 'package:openbible/pages/split_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String home = '/';
  static const String books = '/books';
  static const String manager = '/manager';
  static const String split = '/split';

  static const String readingPlans = '/reading-plans';
  static const String readingPlanNew = '/reading-plans/new';
  static const String readingPlanDetail = '/reading-plans/detail';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return CupertinoPageRoute(builder: (_) => const SplashScreen());
      case home:
        return CupertinoPageRoute(builder: (_) => const HomePage());
      case books:
        return CupertinoPageRoute(
          builder: (_) => const ChooseBookScreen(),
        );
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
        return CupertinoPageRoute(
          builder: (_) => const ReadingPlanDashboard(),
        );
      case readingPlanNew:
        return CupertinoPageRoute(
          builder: (_) => const ReadingPlanSetupScreen(),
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
          builder: (_) => ReadingPlanDetailScreen(
            plan: ReadingPlan.fromJson(planJson),
          ),
        );
      default:
        return CupertinoPageRoute(builder: (_) => const HomePage());
    }
  }
}

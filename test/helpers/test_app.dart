import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/app_theme_provider.dart';
import 'package:openbible/theme/app_theme_type.dart';
import 'package:openbible/theme/theme_presets.dart';
import 'package:provider/provider.dart';

class MockAppThemeProvider extends ChangeNotifier implements AppThemeProvider {
  @override
  AppThemeType get type => AppThemeType.classicDark;

  @override
  AppThemeColors get colors => kThemePresets[AppThemeType.classicDark]!;

  @override
  CupertinoThemeData get themeData => CupertinoThemeData(
        brightness: Brightness.dark,
        primaryColor: CupertinoColors.systemBlue,
        scaffoldBackgroundColor: CupertinoColors.black,
      );

  @override
  void setTheme(AppThemeType type) {}
}

Widget buildTestApp(
  Widget child, {
  List<ChangeNotifierProvider> overrides = const [],
}) {
  return CupertinoApp(
    home: MultiProvider(
      providers: [
        ChangeNotifierProvider<AppThemeProvider>.value(
          value: MockAppThemeProvider(),
        ),
        ...overrides,
      ],
      child: child,
    ),
  );
}

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:provider/provider.dart';

class MockAppThemeProvider extends ChangeNotifier implements AppThemeProvider {
  @override
  AppThemeType get type => AppThemeType.classicDark;

  @override
  AppThemeColors get colors => kThemePresets[AppThemeType.classicDark]!;

  @override
  ThemeData get themeData => buildThemeData(colors);

  @override
  CupertinoThemeData get cupertinoThemeData => buildCupertinoThemeData(colors);

  @override
  void setTheme(AppThemeType type) {}
}

Widget buildTestApp(
  Widget child, {
  List<ChangeNotifierProvider> overrides = const [],
}) {
  final mockTheme = MockAppThemeProvider();
  return MaterialApp(
    theme: mockTheme.themeData,
    home: MultiProvider(
      providers: [
        ChangeNotifierProvider<AppThemeProvider>.value(
          value: mockTheme,
        ),
        ...overrides,
      ],
      child: child,
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/widgets/app_bottom_sheet.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_dialog.dart';
import 'package:openbible/widgets/app_settings_tile.dart';
import 'package:openbible/widgets/app_top_bar.dart';

void main() {
  Widget buildTestContext(Widget child) {
    return MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );
  }

  group('AppCard', () {
    testWidgets('renders child content and responds to tap', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        buildTestContext(
          AppCard(
            onTap: () => tapped = true,
            child: const Text('Card Content'),
          ),
        ),
      );

      expect(find.text('Card Content'), findsOneWidget);
      await tester.tap(find.text('Card Content'));
      expect(tapped, isTrue);
    });
  });

  group('AppTopBar', () {
    testWidgets('renders title text and actions', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppTopBar(
              titleText: 'Top Bar Title',
              actions: [
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Top Bar Title'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });
  });

  group('AppDialog', () {
    testWidgets('renders title, content, and responds to actions', (tester) async {
      var confirmed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => AppDialog(
                      title: const Text('Dialog Title'),
                      content: const Text('Dialog body message'),
                      actions: [
                        AppDialogAction(
                          isDefaultAction: true,
                          onPressed: () {
                            confirmed = true;
                            Navigator.pop(context);
                          },
                          child: const Text('Confirm'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('Open Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Dialog Title'), findsOneWidget);
      expect(find.text('Dialog body message'), findsOneWidget);

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(confirmed, isTrue);
    });
  });

  group('AppBottomSheet', () {
    testWidgets('shows bottom sheet with title and child', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  AppBottomSheet.show(
                    context,
                    title: 'Sheet Title',
                    child: const Text('Sheet Content'),
                  );
                },
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Sheet Title'), findsOneWidget);
      expect(find.text('Sheet Content'), findsOneWidget);
    });
  });

  group('AppSettingsTile', () {
    testWidgets('renders tile with title and subtitle and responds to tap', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        buildTestContext(
          AppSettingsSection(
            title: 'Account',
            children: [
              AppSettingsTile(
                title: 'Profile',
                subtitle: 'Manage user info',
                icon: Icons.person,
                onTap: () => tapped = true,
              ),
            ],
          ),
        ),
      );

      expect(find.text('Account'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Manage user info'), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);

      await tester.tap(find.text('Profile'));
      expect(tapped, isTrue);
    });

    testWidgets('AppSettingsSwitchTile toggles value', (tester) async {
      var switchVal = false;
      await tester.pumpWidget(
        buildTestContext(
          StatefulBuilder(
            builder: (context, setState) => AppSettingsSwitchTile(
              title: 'Notifications',
              value: switchVal,
              onChanged: (val) {
                setState(() => switchVal = val);
              },
            ),
          ),
        ),
      );

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(switchVal, isTrue);
    });
  });
}

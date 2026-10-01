import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/models/lectionary.dart';
import 'package:openbible/pages/lectionary_page.dart';
import 'package:openbible/providers/lectionary_provider.dart';
import 'package:openbible/widgets/app_empty_state.dart';
import 'package:provider/provider.dart';

import '../helpers/test_app.dart';

class MockErrorLectionaryProvider extends ChangeNotifier
    implements LectionaryProvider {
  @override
  bool get isLoading => false;

  @override
  String? get error => 'Lectionary database not found';

  @override
  List<EotcReading> get eotcReadings => [];

  @override
  List<EotcSeason> get eotcSeasons => [];

  @override
  MekaneDay? get mekaneDay => null;

  @override
  List<MekaneReading> get mekaneReadings => [];

  @override
  List<MekaneDay> get mekaneDaysByYear => [];

  @override
  Future<void> loadEotcReadings(int month, int day) async {}

  @override
  Future<void> loadEotcSeasons() async {}

  @override
  Future<void> loadMekaneDay(int year, int routeDay) async {}

  @override
  Future<void> loadMekaneToday(int dayOfYear) async {}

  @override
  Future<void> loadMekaneDaysByYear(int year) async {}

  @override
  void clear() {}
}

void main() {
  testWidgets('LectionaryPage displays AppEmptyState and no button when error occurs', (tester) async {
    final mockProvider = MockErrorLectionaryProvider();

    await tester.pumpWidget(
      buildTestApp(
        const LectionaryPage(embedded: true),
        overrides: [
          ChangeNotifierProvider<LectionaryProvider>.value(value: mockProvider),
        ],
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(AppEmptyState), findsOneWidget);
    expect(find.text('No Lectionary Installed'), findsOneWidget);
    expect(
      find.text(
        'Download Ethiopian Orthodox or EECMY lectionaries from Study Resources to view daily readings.',
      ),
      findsOneWidget,
    );
    expect(find.text('Open Study Resources'), findsNothing);
  });
}

import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/widgets/glass_button.dart';
import 'package:openbible/widgets/glass_card.dart';
import 'package:openbible/widgets/glass_dialog.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';
import 'package:openbible/widgets/glass_chip.dart';
import 'package:openbible/widgets/glass_search_bar.dart';
import '../helpers/test_app.dart';

Widget buildApp(Widget child) => buildTestApp(child);

void main() {
  group('GlassCard', () {
    testWidgets('renders child widget', (tester) async {
      await tester.pumpWidget(
        buildApp(const GlassCard(child: Text('Card Content'))),
      );

      expect(find.text('Card Content'), findsOneWidget);
    });

    testWidgets('responds to tap when onTap provided', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        buildApp(GlassCard(
          child: const Text('Tappable'),
          onTap: () => tapped = true,
        )),
      );

      await tester.tap(find.text('Tappable'));
      expect(tapped, isTrue);
    });
  });

  group('GlassButton', () {
    testWidgets('renders child and responds to press', (tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        buildApp(GlassButton(
          onPressed: () => pressed = true,
          child: const Text('Press Me'),
        )),
      );

      expect(find.text('Press Me'), findsOneWidget);
      await tester.tap(find.text('Press Me'));
      expect(pressed, isTrue);
    });

    testWidgets('does not respond when onPressed is null', (tester) async {
      await tester.pumpWidget(
        buildApp(const GlassButton(
          onPressed: null,
          child: Text('Disabled'),
        )),
      );

      expect(find.text('Disabled'), findsOneWidget);
    });
  });

  group('GlassNavigationBar', () {
    testWidgets('renders middle widget', (tester) async {
      await tester.pumpWidget(
        buildApp(const GlassNavigationBar(
          middle: Text('Nav Title'),
        )),
      );

      expect(find.text('Nav Title'), findsOneWidget);
    });

    testWidgets('renders leading and trailing widgets', (tester) async {
      await tester.pumpWidget(
        buildApp(const GlassNavigationBar(
          leading: Text('Back'),
          middle: Text('Title'),
          trailing: Text('Done'),
        )),
      );

      expect(find.text('Back'), findsOneWidget);
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
    });

    testWidgets('has correct preferredSize', (tester) async {
      final navBar = GlassNavigationBar(middle: const Text('Test'));
      expect(navBar.preferredSize, const Size.fromHeight(44.0));
    });
  });

  group('GlassDialog', () {
    testWidgets('renders title and content', (tester) async {
      await tester.pumpWidget(
        buildApp(GlassDialog(
          title: const Text('Dialog Title'),
          content: const Text('Dialog Content'),
          actions: [
            GlassDialogAction(
              onPressed: () {},
              isDefaultAction: true,
              child: const Text('OK'),
            ),
          ],
        )),
      );

      expect(find.text('Dialog Title'), findsOneWidget);
      expect(find.text('Dialog Content'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
    });

    testWidgets('responds to action press', (tester) async {
      bool confirmed = false;
      await tester.pumpWidget(
        buildApp(GlassDialog(
          title: const Text('Confirm'),
          actions: [
            GlassDialogAction(
              onPressed: () {},
              child: const Text('Cancel'),
            ),
            GlassDialogAction(
              onPressed: () => confirmed = true,
              isDefaultAction: true,
              child: const Text('Confirm'),
            ),
          ],
        )),
      );

      await tester.tap(find.widgetWithText(CupertinoButton, 'Confirm'));
      expect(confirmed, isTrue);
    });
  });

  group('GlassChip', () {
    testWidgets('renders label text', (tester) async {
      await tester.pumpWidget(
        buildApp(const GlassChip(label: 'Filter')),
      );

      expect(find.text('Filter'), findsOneWidget);
    });

    testWidgets('responds to tap', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        buildApp(GlassChip(
          label: 'Option',
          onTap: () => tapped = true,
        )),
      );

      await tester.tap(find.text('Option'));
      expect(tapped, isTrue);
    });
  });

  group('GlassSearchBar', () {
    testWidgets('renders with placeholder text', (tester) async {
      await tester.pumpWidget(
        buildApp(GlassSearchBar(
          controller: TextEditingController(),
          placeholder: 'Search verses',
        )),
      );

      expect(find.text('Search verses'), findsOneWidget);
    });

    testWidgets('calls onChanged when text is entered', (tester) async {
      String? searchText;
      await tester.pumpWidget(
        buildApp(GlassSearchBar(
          controller: TextEditingController(),
          placeholder: 'Search',
          onChanged: (v) => searchText = v,
        )),
      );

      await tester.enterText(find.byType(CupertinoTextField), 'faith');
      expect(searchText, 'faith');
    });
  });
}

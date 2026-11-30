import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/widgets/verse_selection_bar.dart';
import '../helpers/test_app.dart';

void main() {
  group('VerseSelectionBar', () {
    testWidgets('hides Remove button when selection is not bookmarked', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          Scaffold(
            body: VerseSelectionBar(
              count: 1,
              combinedText: 'In the beginning',
              reference: 'Genesis 1:1',
              book: 'Genesis',
              chapter: 1,
              bookKey: 1,
              versionId: 'KJV.sqlite',
              verseNumbers: const ['1'],
              onExit: () {},
              onBookmarkWithColor: (_) {},
              hasBookmarkedSelection: false,
            ),
          ),
        ),
      );

      expect(find.text('Remove'), findsNothing);
    });

    testWidgets('shows Remove button and triggers callback when bookmarked', (
      tester,
    ) async {
      var removed = false;
      await tester.pumpWidget(
        buildTestApp(
          Scaffold(
            body: VerseSelectionBar(
              count: 1,
              combinedText: 'In the beginning',
              reference: 'Genesis 1:1',
              book: 'Genesis',
              chapter: 1,
              bookKey: 1,
              versionId: 'KJV.sqlite',
              verseNumbers: const ['1'],
              onExit: () {},
              onBookmarkWithColor: (_) {},
              hasBookmarkedSelection: true,
              onRemoveBookmarks: () => removed = true,
            ),
          ),
        ),
      );

      expect(find.text('Remove'), findsOneWidget);
      await tester.tap(find.text('Remove'));
      await tester.pump();
      expect(removed, isTrue);
    });
  });
}

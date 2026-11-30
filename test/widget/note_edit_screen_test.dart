import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/pages/note_edit_screen.dart';
import '../helpers/test_app.dart';

void main() {
  group('NoteEditScreen unsaved changes prompt', () {
    testWidgets('pops immediately when there are no unsaved changes', (
      tester,
    ) async {
      Object? poppedResult = 'sentinel';
      await tester.pumpWidget(
        buildTestApp(
          Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  poppedResult = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NoteEditScreen()),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Unsaved Changes'), findsNothing);
      expect(poppedResult, isNull);
    });

    testWidgets(
      'prompts to save or discard when text is entered and back is pressed',
      (tester) async {
        Object? poppedResult = 'sentinel';
        await tester.pumpWidget(
          buildTestApp(
            Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    poppedResult = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NoteEditScreen()),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'My new prayer note');
        await tester.pump();

        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(find.text('Unsaved Changes'), findsOneWidget);
        expect(find.text('Discard'), findsOneWidget);
        expect(find.text('Save'), findsNWidgets(2));

        await tester.tap(find.text('Discard'));
        await tester.pumpAndSettle();

        expect(poppedResult, isNull);
      },
    );

    testWidgets('saves edited note when Save is chosen in prompt', (
      tester,
    ) async {
      Object? poppedResult;
      final existingNote = Note(
        id: 1,
        localId: 10,
        title: 'Old',
        content: 'Initial note',
        date: DateTime(2025, 1, 1),
      );

      await tester.pumpWidget(
        buildTestApp(
          Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  poppedResult = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NoteEditScreen(note: existingNote),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Updated note content');
      await tester.pump();

      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save').last);
      await tester.pumpAndSettle();

      expect(poppedResult, isA<Map<String, dynamic>>());
      final map = poppedResult as Map<String, dynamic>;
      expect(map['content'], 'Updated note content');
      expect(map['localId'], 10);
    });
  });
}

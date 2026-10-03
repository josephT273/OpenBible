import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/utils/bible_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('countBibleWordOccurrences', () {
    test('returns empty map when words list is empty', () async {
      final counts = await countBibleWordOccurrences(
        [],
        'KJV.sqlite',
      );
      expect(counts, isEmpty);
    });

    test('returns empty map when bible file is not downloaded/present', () async {
      final counts = await countBibleWordOccurrences(
        ['God'],
        'non_existent_bible.sqlite',
      );
      expect(counts, isEmpty);
    });

    test('handles whitespace words cleanly without crashing', () async {
      final counts = await countBibleWordOccurrences(
        ['   ', ''],
        'non_existent_bible.sqlite',
      );
      expect(counts, isEmpty);
    });
  });
}

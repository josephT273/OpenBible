import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/services/settings_service.dart';
import 'package:openbible/utils/bible_versions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BibleProvider', () {
    late BibleProvider provider;

    setUp(() {
      SettingsService.instance.clearCache();
      provider = BibleProvider();
    });

    test('getDefaultSplitA returns fallback when versions empty', () {
      final splitA = provider.getDefaultSplitA();
      expect(splitA, isNotNull);
      expect(splitA.file, 'KJV.sqlite');
    });

    test('getDefaultSplitB returns fallback when versions empty', () {
      final splitB = provider.getDefaultSplitB();
      expect(splitB, isNotNull);
      expect(splitB.file, 'KJV.sqlite');
    });

    test('getDefaultSplitA returns currentVersion when set', () async {
      final testVersion = BibleVersion(
        id: 'bsb',
        name: 'Berean Standard Bible',
        description: 'BSB',
        language: 'en',
        file: 'bsb.sqlite',
        coverImage: '',
      );
      await provider.setCurrentVersion(testVersion);

      final splitA = provider.getDefaultSplitA();
      expect(splitA.id, 'bsb');
      expect(splitA.file, 'bsb.sqlite');
    });

    test('navigateToVerse sets pendingNavigation and switchToBibleTab', () {
      provider.navigateToVerse(book: 'Psalms', chapter: 23, verse: '1');
      expect(provider.pendingNavigation, isNotNull);
      expect(provider.pendingNavigation?['book'], 'Psalms');
      expect(provider.pendingNavigation?['chapter'], 23);
      expect(provider.pendingNavigation?['verse'], '1');
      expect(provider.switchToBibleTab, isTrue);

      provider.clearPendingNavigation();
      expect(provider.pendingNavigation, isNull);
      expect(provider.switchToBibleTab, isFalse);
    });

    test('changeBibleVersion preserves current reading state', () async {
      final settings = SettingsService.instance;
      await settings.put('lastBook', 19); // Psalms
      await settings.put('lastChapter', 23); // Chapter 23

      await provider.changeBibleVersion('asv.sqlite');

      expect(settings.get('lastBook'), 19);
      expect(settings.get('lastChapter'), 23);
      expect(settings.get('lastVersion'), 'asv.sqlite');
      expect(settings.get('lastBook_asv.sqlite'), 19);
      expect(settings.get('lastChapter_asv.sqlite'), 23);
    });
  });
}

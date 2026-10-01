import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/utils/bible_versions.dart';

void main() {
  group('BibleProvider', () {
    late BibleProvider provider;
    late Directory tempDir;

    setUpAll(() async {
      tempDir = await Directory.systemTemp.createTemp('hive_test');
      Hive.init(tempDir.path);
    });

    tearDownAll(() async {
      await Hive.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    setUp(() {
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
      provider.setCurrentVersion(testVersion);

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
      final settingsBox = await Hive.openBox('settings');
      await settingsBox.put('lastBook', 19); // Psalms
      await settingsBox.put('lastChapter', 23); // Chapter 23

      await provider.changeBibleVersion('asv.sqlite');

      expect(settingsBox.get('lastBook'), 19);
      expect(settingsBox.get('lastChapter'), 23);
      expect(settingsBox.get('lastVersion'), 'asv.sqlite');
      expect(settingsBox.get('lastBook_asv.sqlite'), 19);
      expect(settingsBox.get('lastChapter_asv.sqlite'), 23);
    });
  });
}

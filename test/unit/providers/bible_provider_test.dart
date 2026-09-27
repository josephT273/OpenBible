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
  });
}

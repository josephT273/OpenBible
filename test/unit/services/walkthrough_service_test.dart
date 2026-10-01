import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/services/walkthrough_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WalkthroughService', () {
    late Directory tempDir;

    setUpAll(() async {
      tempDir = await Directory.systemTemp.createTemp('walkthrough_hive_test');
      Hive.init(tempDir.path);
    });

    tearDownAll(() async {
      await Hive.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    setUp(() async {
      final box = await Hive.openBox('settings');
      await box.clear();
    });

    test('availableTours contains home and bible tours', () {
      final tourIds = WalkthroughService.availableTours.map((t) => t.id).toList();
      expect(tourIds, contains(WalkthroughService.tourHome));
      expect(tourIds, contains(WalkthroughService.tourBible));
      expect(WalkthroughService.availableTours.length, greaterThanOrEqualTo(2));
    });

    test('isCompleted returns false by default', () async {
      final completed = await WalkthroughService.isCompleted('sample_tour');
      expect(completed, isFalse);
    });

    test('markCompleted sets completion flag to true', () async {
      await WalkthroughService.markCompleted('sample_tour');
      final completed = await WalkthroughService.isCompleted('sample_tour');
      expect(completed, isTrue);
    });

    test('reset clears the completion flag to false', () async {
      await WalkthroughService.markCompleted('sample_tour');
      expect(await WalkthroughService.isCompleted('sample_tour'), isTrue);

      await WalkthroughService.reset('sample_tour');
      expect(await WalkthroughService.isCompleted('sample_tour'), isFalse);
    });

    test('resetAll resets all registered and prefixed tours', () async {
      await WalkthroughService.markCompleted(WalkthroughService.tourHome);
      await WalkthroughService.markCompleted(WalkthroughService.tourBible);
      await WalkthroughService.markCompleted('custom_tour');

      expect(await WalkthroughService.isCompleted(WalkthroughService.tourHome), isTrue);
      expect(await WalkthroughService.isCompleted(WalkthroughService.tourBible), isTrue);
      expect(await WalkthroughService.isCompleted('custom_tour'), isTrue);

      await WalkthroughService.resetAll();

      expect(await WalkthroughService.isCompleted(WalkthroughService.tourHome), isFalse);
      expect(await WalkthroughService.isCompleted(WalkthroughService.tourBible), isFalse);
      expect(await WalkthroughService.isCompleted('custom_tour'), isFalse);
    });
  });
}

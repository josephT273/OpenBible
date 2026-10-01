import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/services/notification_service.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    tz_data.initializeTimeZones();
  });

  group('NotificationService convertUserTimeToZonedTime', () {
    final service = NotificationService.instance;

    test('scheduled times for 7 days always fall on 7 distinct consecutive days with unique weekdays', () {
      final now = tz.TZDateTime.now(tz.local);

      // Test with an hour in the past (e.g. now.hour - 1 or 0:00)
      final pastHour = (now.hour - 1 + 24) % 24;
      final pastTimes = List.generate(
        7,
        (i) => service.convertUserTimeToZonedTime(pastHour, 0, i),
      );

      final pastDays = pastTimes.map((t) => '${t.year}-${t.month}-${t.day}').toSet();
      final pastWeekdays = pastTimes.map((t) => t.weekday).toSet();

      expect(pastDays.length, 7, reason: 'All 7 days must be distinct calendar days');
      expect(pastWeekdays.length, 7, reason: 'All 7 days must have unique days of the week');
      for (final t in pastTimes) {
        expect(t.isAfter(now), isTrue, reason: 'Scheduled time must be in the future');
        expect(t.hour, pastHour);
        expect(t.minute, 0);
      }

      // Test with an hour in the future (e.g. now.hour + 2 or 23:59)
      final futureHour = (now.hour + 2) % 24;
      final futureTimes = List.generate(
        7,
        (i) => service.convertUserTimeToZonedTime(futureHour, 30, i),
      );

      final futureDays = futureTimes.map((t) => '${t.year}-${t.month}-${t.day}').toSet();
      final futureWeekdays = futureTimes.map((t) => t.weekday).toSet();

      expect(futureDays.length, 7, reason: 'All 7 future days must be distinct');
      expect(futureWeekdays.length, 7, reason: 'All 7 future days must have unique days of the week');
      for (final t in futureTimes) {
        expect(t.isAfter(now), isTrue);
        expect(t.hour, futureHour);
        expect(t.minute, 30);
      }
    });

    test('notificationIdForPlan generates consistent IDs within expected range', () {
      final id1 = NotificationService.notificationIdForPlan('plan_abc');
      final id2 = NotificationService.notificationIdForPlan('plan_abc');
      final idOther = NotificationService.notificationIdForPlan('plan_xyz');

      expect(id1, equals(id2));
      expect(id1, isPositive);
      expect(idOther, isPositive);
    });
  });
}

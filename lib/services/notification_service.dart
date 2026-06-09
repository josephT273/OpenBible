import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/utils/daily_verse_io.dart'
    if (dart.library.html) 'package:openbible/utils/daily_verse_web_stub.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService _instance = NotificationService._();
  static NotificationService get instance => _instance;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // Daily Verse channel
  static const String _dailyVerseChannelId = 'daily_verse_1';
  static const String _dailyVerseChannelName = 'open_bible_daily_verse';
  static const String _dailyVerseChannelDescription =
      'Daily Bible Verse Notifications';

  // Reading Plan channel
  static const String _readingPlanChannelId = 'reading_plan_channel';
  static const String _readingPlanChannelName = 'open_bible_reading_plans';
  static const String _readingPlanChannelDescription =
      'Reading Plan Reminder Notifications';

  static const int _dailyVerseNotificationId = 1001;
  static const int _readingPlanNotificationBase = 2000;

  static const String _enabledKey = 'notification_enabled';
  static const String _hourKey = 'notification_hour';
  static const String _minuteKey = 'notification_minute';
  static const String _scheduledKey = 'notification_scheduled';
  static const String _tzNameKey = 'tz_name';

  bool _initialized = false;
  bool get isInitialized => _initialized;

  // ─── Initialization ─────────────────────────────────────────────────────────

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    await _detectTimezone();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const linuxSettings = LinuxInitializationSettings(
      defaultActionName: 'Open',
    );
    const macosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
      linux: linuxSettings,
      macOS: macosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    _initialized = true;
  }

  Future<void> _detectTimezone() async {
    try {
      final saved = await _getTimezoneName();
      if (saved != null) {
        tz.setLocalLocation(tz.getLocation(saved));
        return;
      }
    } catch (_) {}

    try {
      final name = DateTime.now().timeZoneName;
      tz.setLocalLocation(tz.getLocation(name));
      await _setTimezoneName(name);
      return;
    } catch (_) {}

    try {
      final offset = DateTime.now().timeZoneOffset;
      for (final entry in tz.timeZoneDatabase.locations.entries) {
        try {
          final locNow = tz.TZDateTime.now(entry.value);
          if (locNow.timeZoneOffset == offset) {
            tz.setLocalLocation(tz.getLocation(entry.key));
            await _setTimezoneName(entry.key);
            return;
          }
        } catch (_) {}
      }
    } catch (_) {}

    tz.setLocalLocation(tz.UTC);
  }

  Future<String?> _getTimezoneName() async {
    final box = await Hive.openBox('settings');
    return box.get(_tzNameKey) as String?;
  }

  Future<void> _setTimezoneName(String name) async {
    final box = await Hive.openBox('settings');
    await box.put(_tzNameKey, name);
  }

  void _onNotificationResponse(NotificationResponse response) {}

  // ─── Settings ───────────────────────────────────────────────────────────────

  Future<Box> _getSettingsBox() => Hive.openBox('settings');

  Future<bool> isNotificationEnabled() async {
    final box = await _getSettingsBox();
    return box.get(_enabledKey, defaultValue: false) as bool;
  }

  Future<({int hour, int minute})> getNotificationTime() async {
    final box = await _getSettingsBox();
    final hour = box.get(_hourKey, defaultValue: 7) as int;
    final minute = box.get(_minuteKey, defaultValue: 0) as int;
    return (hour: hour, minute: minute);
  }

  Future<void> setNotificationEnabled(bool enabled) async {
    final box = await _getSettingsBox();
    await box.put(_enabledKey, enabled);
  }

  Future<void> setNotificationTime({
    required int hour,
    required int minute,
  }) async {
    final box = await _getSettingsBox();
    await box.put(_hourKey, hour);
    await box.put(_minuteKey, minute);
  }

  // ─── Time Conversion ────────────────────────────────────────────────────────

  tz.TZDateTime convertUserTimeToZonedTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  // ─── Notification ID Helpers ────────────────────────────────────────────────

  static int notificationIdForPlan(String planId) {
    return _readingPlanNotificationBase + (planId.hashCode.abs() % 8000);
  }

  // ─── Daily Verse Text ───────────────────────────────────────────────────────

  Future<String> _loadDailyVerseText() async {
    try {
      final verse = await loadDailyVerseFromDatabase();
      if (verse != null &&
          verse['text'] != null &&
          (verse['text'] as String).isNotEmpty) {
        final text = verse['text'] as String;
        final ref = verse['verse'] as String?;
        if (ref != null && ref.isNotEmpty) {
          return '$text —$ref';
        }
        return text;
      }
    } catch (_) {}

    return 'Open the app to read today\'s verse.';
  }

  // ─── Scheduling Helper ──────────────────────────────────────────────────────

  /// Returns true if scheduling succeeded (exact or inexact).
  Future<bool> _scheduleWithFallback({
    required int id,
    required String? title,
    required String? body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails details,
  }) async {
    // Try exact scheduling first (requires SCHEDULE_EXACT_ALARM permission)
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      return true;
    } on PlatformException catch (e) {
      if (e.code == 'exact_alarms_not_permitted') {
        debugPrint(
          'NotificationService: exact alarm permission not granted, '
          'using inexact scheduling',
        );
      } else {
        debugPrint('NotificationService: zonedSchedule failed: ${e.message}');
        return false;
      }
    } catch (_) {
      // zonedSchedule is only supported on Android, iOS, and macOS.
      debugPrint(
        'NotificationService: zonedSchedule not supported on this platform',
      );
      return false;
    }

    // Fallback: schedule without exact alarm permission
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      return true;
    } catch (_) {
      debugPrint(
        'NotificationService: fallback zonedSchedule also failed',
      );
      return false;
    }
  }

  // ─── Daily Verse Notification ───────────────────────────────────────────────

  Future<void> scheduleDailyVerseNotification({bool force = false}) async {
    if (!_initialized) await initialize();

    final enabled = await isNotificationEnabled();
    if (!enabled) return;

    if (force) {
      await cancelDailyVerseNotification();
    } else if (await isNotificationScheduled()) {
      return;
    }

    final verseText = await _loadDailyVerseText();
    final time = await getNotificationTime();
    final scheduledDate = convertUserTimeToZonedTime(time.hour, time.minute);

    final androidDetails = AndroidNotificationDetails(
      _dailyVerseChannelId,
      _dailyVerseChannelName,
      channelDescription: _dailyVerseChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails();
    const linuxDetails = LinuxNotificationDetails(
      defaultActionName: 'Open',
    );
    const macosDetails = DarwinNotificationDetails();

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      linux: linuxDetails,
      macOS: macosDetails,
    );

    final scheduled = await _scheduleWithFallback(
      id: _dailyVerseNotificationId,
      title: 'Daily Bible Verse',
      body: verseText,
      scheduledDate: scheduledDate,
      details: details,
    );
    if (scheduled) {
      final box = await _getSettingsBox();
      await box.put(_scheduledKey, true);
    }
  }

  Future<void> cancelDailyVerseNotification() async {
    try {
      await _plugin.cancel(_dailyVerseNotificationId);
      final box = await _getSettingsBox();
      await box.put(_scheduledKey, false);
    } catch (e) {
      debugPrint('Error cancelling notification: $e');
    }
  }

  Future<bool> isNotificationScheduled() async {
    final box = await _getSettingsBox();
    return box.get(_scheduledKey, defaultValue: false) as bool;
  }

  // ─── Reading Plan Notification ──────────────────────────────────────────────

  Future<void> scheduleReadingPlanNotification(ReadingPlan plan) async {
    if (!_initialized) await initialize();
    if (!plan.reminderEnabled) return;

    final id = notificationIdForPlan(plan.id);

    // Cancel any existing notification for this plan before scheduling
    await _plugin.cancel(id);

    final verseText = await _loadDailyVerseText();
    final scheduledDate = convertUserTimeToZonedTime(
      plan.reminderHour,
      plan.reminderMinute,
    );

    final androidDetails = AndroidNotificationDetails(
      _readingPlanChannelId,
      _readingPlanChannelName,
      channelDescription: _readingPlanChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails();
    const linuxDetails = LinuxNotificationDetails(
      defaultActionName: 'Open',
    );
    const macosDetails = DarwinNotificationDetails();

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      linux: linuxDetails,
      macOS: macosDetails,
    );

    await _scheduleWithFallback(
      id: id,
      title: 'Reading Plan: ${plan.name}',
      body: verseText,
      scheduledDate: scheduledDate,
      details: details,
    );
  }

  Future<void> cancelNotification(int id) async {
    try {
      await _plugin.cancel(id);
    } catch (e) {
      debugPrint('Error cancelling notification $id: $e');
    }
  }

  // ─── Rescheduling ───────────────────────────────────────────────────────────

  Future<void> rescheduleNotifications() async {
    final enabled = await isNotificationEnabled();
    if (!enabled) {
      if (await isNotificationScheduled()) {
        await cancelDailyVerseNotification();
      }
      return;
    }
    // Always force on app start to recover from reboot/app update
    await scheduleDailyVerseNotification(force: true);
  }

  Future<void> rescheduleReadingPlanNotifications() async {
    try {
      final box = await Hive.openBox('reading_plans');
      final raw = box.get('plans') as List? ?? [];
      for (final item in raw) {
        try {
          final map = Map<String, dynamic>.from(item as Map);
          final plan = ReadingPlan.fromJson(map);
          if (plan.reminderEnabled) {
            await scheduleReadingPlanNotification(plan);
          } else {
            await cancelNotification(notificationIdForPlan(plan.id));
          }
        } catch (_) {}
      }
    } catch (_) {}
  }

  Future<void> rescheduleAll() async {
    await rescheduleNotifications();
    await rescheduleReadingPlanNotifications();
  }

  // ─── Test Notification ──────────────────────────────────────────────────────

  Future<void> showTestNotification() async {
    if (!_initialized) await initialize();

    final verseText = await _loadDailyVerseText();

    final androidDetails = AndroidNotificationDetails(
      _dailyVerseChannelId,
      _dailyVerseChannelName,
      channelDescription: _dailyVerseChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails();
    const linuxDetails = LinuxNotificationDetails(
      defaultActionName: 'Open',
    );
    const macosDetails = DarwinNotificationDetails();

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      linux: linuxDetails,
      macOS: macosDetails,
    );

    await _plugin.show(
      0,
      'Daily Bible Verse',
      verseText,
      details,
    );
  }

  // ─── Permissions ────────────────────────────────────────────────────────────

  Future<bool> requestPermissions() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await android.requestNotificationsPermission();
      try {
        await android.requestExactAlarmsPermission();
      } catch (_) {}
    }

    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    final macos = _plugin.resolvePlatformSpecificImplementation<
        MacOSFlutterLocalNotificationsPlugin>();
    if (macos != null) {
      await macos.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    return true;
  }
}

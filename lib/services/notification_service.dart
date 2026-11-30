import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:convert';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/services/settings_service.dart';
import 'package:openbible/utils/daily_verse_io.dart'
    if (dart.library.html) 'package:openbible/utils/daily_verse_web_stub.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final StreamController<String> _tapPayloadController =
      StreamController<String>.broadcast();
  static Stream<String> get onNotificationTapped =>
      _tapPayloadController.stream;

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

  bool _initialized = false;
  bool get isInitialized => _initialized;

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
    const windowsSettings = WindowsInitializationSettings(
      appName: 'OpenBible',
      appUserModelId: 'com.openbible.app',
      guid: '6e7d7e1a-1c2b-4f9a-8b3e-2d5f6a8c9b0e',
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
      linux: linuxSettings,
      macOS: macosSettings,
      windows: windowsSettings,
    );

    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    _initialized = true;
  }

  Future<void> _detectTimezone() async {
    try {
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      final timezone = timezoneInfo.identifier;
      debugPrint("Detected timezone: $timezone");

      if (timezone == 'UTC' && DateTime.now().timeZoneOffset != Duration.zero) {
        _setTimezoneByOffset();
      } else {
        tz.setLocalLocation(tz.getLocation(timezone));
      }
    } catch (e) {
      debugPrint("Timezone detection failed: $e");
      _setTimezoneByOffset();
    }
  }

  void _setTimezoneByOffset() {
    try {
      final offset = DateTime.now().timeZoneOffset;
      final totalMinutes = offset.inMinutes;
      final tzName = _offsetToTimezone(totalMinutes);
      debugPrint("Using offset-based timezone: $tzName");
      tz.setLocalLocation(tz.getLocation(tzName));
    } catch (e) {
      debugPrint("Offset fallback failed: $e");
      tz.setLocalLocation(tz.getLocation('UTC'));
    }
  }

  String _offsetToTimezone(int minutes) {
    const timezoneMap = {
      -600: 'Pacific/Honolulu',
      -480: 'America/Los_Angeles',
      -420: 'America/Denver',
      -360: 'America/Chicago',
      -300: 'America/New_York',
      -240: 'America/Halifax',
      -210: 'America/St_Johns',
      -180: 'America/Sao_Paulo',
      -60: 'Atlantic/Azores',
      0: 'UTC',
      60: 'Europe/London',
      120: 'Europe/Helsinki',
      180: 'Africa/Nairobi',
      210: 'Asia/Tehran',
      240: 'Asia/Dubai',
      270: 'Asia/Kabul',
      300: 'Asia/Karachi',
      330: 'Asia/Kolkata',
      345: 'Asia/Kathmandu',
      360: 'Asia/Dhaka',
      390: 'Asia/Yangon',
      420: 'Asia/Bangkok',
      480: 'Asia/Shanghai',
      540: 'Asia/Tokyo',
      570: 'Australia/Adelaide',
      600: 'Australia/Sydney',
      630: 'Australia/Lord_Howe',
      660: 'Pacific/Noumea',
      720: 'Pacific/Auckland',
      780: 'Pacific/Fiji',
    };
    return timezoneMap[minutes] ?? 'UTC';
  }

  void _onNotificationResponse(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null && payload.isNotEmpty) {
      _tapPayloadController.add(payload);
    }
  }

  // ─── Settings ───────────────────────────────────────────────────────────────

  SettingsService get _settings => SettingsService.instance;

  Future<bool> isNotificationEnabled() async {
    return _settings.getBool(_enabledKey, false);
  }

  Future<({int hour, int minute})> getNotificationTime() async {
    final hour = _settings.getInt(_hourKey, 7);
    final minute = _settings.getInt(_minuteKey, 0);
    return (hour: hour, minute: minute);
  }

  Future<void> setNotificationEnabled(bool enabled) async {
    await _settings.put(_enabledKey, enabled);
  }

  Future<void> setNotificationTime({
    required int hour,
    required int minute,
  }) async {
    await _settings.put(_hourKey, hour);
    await _settings.put(_minuteKey, minute);
  }

  // ─── Time Conversion ────────────────────────────────────────────────────────

  tz.TZDateTime convertUserTimeToZonedTime(
    int hour,
    int minute, [
    int dayOffset = 0,
  ]) {
    final now = tz.TZDateTime.now(tz.local);
    var firstOccurrence = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (firstOccurrence.isBefore(now)) {
      firstOccurrence = firstOccurrence.add(const Duration(days: 1));
    }
    return firstOccurrence.add(Duration(days: dayOffset));
  }

  // ─── Notification ID Helpers ────────────────────────────────────────────────

  static int notificationIdForPlan(String planId) {
    return _readingPlanNotificationBase + (planId.hashCode.abs() % 8000);
  }

  // ─── Daily Verse Text ───────────────────────────────────────────────────────

  Future<String> _loadDailyVerseText([DateTime? date]) async {
    try {
      final verse = await loadDailyVerseFromDatabase(date);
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

  Future<bool> _canScheduleExactAlarms() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return false;
    try {
      return await android.canScheduleExactNotifications() ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _scheduleWithFallback({
    required int id,
    required String? title,
    required String? body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails details,
    DateTimeComponents? matchDateTimeComponents,
    String? payload,
  }) async {
    final canExact = await _canScheduleExactAlarms();

    Future<void> schedule(AndroidScheduleMode mode) {
      return _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: mode,
        matchDateTimeComponents: matchDateTimeComponents,
        payload: payload,
      );
    }

    if (canExact) {
      try {
        await schedule(AndroidScheduleMode.exactAllowWhileIdle);
        return true;
      } catch (e) {
        debugPrint('Exact alarm failed for $id: $e');
      }
    }

    try {
      await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
      return true;
    } catch (e) {
      debugPrint('Fallback failed for $id: $e');
      return false;
    }
  }

  Future<void> scheduleDailyVerseNotification({bool force = false}) async {
    if (!_initialized) await initialize();

    final enabled = await isNotificationEnabled();
    if (!enabled) return;

    if (force) {
      await cancelDailyVerseNotification();
    } else if (await isNotificationScheduled()) {
      return;
    }

    // Cancel existing scheduled daily verse notifications before scheduling new ones
    await cancelDailyVerseNotification();

    final time = await getNotificationTime();

    debugPrint("Local timezone: ${tz.local.name}");
    debugPrint("Current: ${tz.TZDateTime.now(tz.local)}");

    final androidDetails = AndroidNotificationDetails(
      _dailyVerseChannelId,
      _dailyVerseChannelName,
      channelDescription: _dailyVerseChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails();
    const linuxDetails = LinuxNotificationDetails(defaultActionName: 'Open');
    const macosDetails = DarwinNotificationDetails();
    const windowsDetails = WindowsNotificationDetails();

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      linux: linuxDetails,
      macOS: macosDetails,
      windows: windowsDetails,
    );

    bool anyScheduled = false;
    for (int i = 0; i < 7; i++) {
      final scheduledDate = convertUserTimeToZonedTime(
        time.hour,
        time.minute,
        i,
      );
      final verseText = await _loadDailyVerseText(scheduledDate);

      final scheduled = await _scheduleWithFallback(
        id: _dailyVerseNotificationId + i,
        title: 'Daily Bible Verse',
        body: verseText,
        scheduledDate: scheduledDate,
        details: details,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: 'daily_verse',
      );
      if (scheduled) anyScheduled = true;
    }

    if (anyScheduled) {
      await _settings.put(_scheduledKey, true);
      debugPrint(
        'Daily verse notifications scheduled for next 7 days at '
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      );
    } else {
      debugPrint('Failed to schedule daily verse notification');
    }
  }

  Future<void> cancelDailyVerseNotification() async {
    try {
      for (int i = 0; i < 7; i++) {
        await _plugin.cancel(id: _dailyVerseNotificationId + i);
      }
      await _plugin.cancel(
        id: 1000,
      ); // Also cancel legacy ID 1000 if previously scheduled
      await _settings.put(_scheduledKey, false);
    } catch (e) {
      debugPrint('Error cancelling notification: $e');
    }
  }

  Future<bool> isNotificationScheduled() async {
    return _settings.getBool(_scheduledKey, false);
  }

  // ─── Reading Plan Notification ──────────────────────────────────────────────

  Future<void> scheduleReadingPlanNotification(ReadingPlan plan) async {
    if (!_initialized) await initialize();
    if (!plan.reminderEnabled) return;

    final id = notificationIdForPlan(plan.id);

    // Cancel any existing notification for this plan before scheduling
    await _plugin.cancel(id: id);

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
    const linuxDetails = LinuxNotificationDetails(defaultActionName: 'Open');
    const macosDetails = DarwinNotificationDetails();
    const windowsDetails = WindowsNotificationDetails();

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      linux: linuxDetails,
      macOS: macosDetails,
      windows: windowsDetails,
    );

    final scheduled = await _scheduleWithFallback(
      id: id,
      title: 'Reading Plan: ${plan.name}',
      body: "Time for today's reading in ${plan.name}",
      scheduledDate: scheduledDate,
      details: details,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'plan:${plan.id}',
    );
    if (!scheduled) {
      debugPrint('Failed to schedule notification for plan: ${plan.name}');
    }
  }

  Future<void> cancelNotification(int id) async {
    try {
      await _plugin.cancel(id: id);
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
    debugPrint('Rescheduling notifications...');
    await scheduleDailyVerseNotification(force: true);
  }

  Future<void> rescheduleReadingPlanNotifications() async {
    try {
      final dbPlans = await AppDatabase.instance.getAllReadingPlans();
      for (final p in dbPlans) {
        try {
          List<String> books = [];
          try {
            books = (jsonDecode(p.books) as List).cast<String>();
          } catch (_) {}
          final plan = ReadingPlan(
            id: p.id,
            name: p.name,
            type: ScheduleType.values.firstWhere(
              (e) => e.name == p.type,
              orElse: () => ScheduleType.daily,
            ),
            startDate: p.startDate,
            endDate: p.endDate,
            books: books,
            createdAt: p.createdAt,
            reminderEnabled: p.reminderEnabled,
            reminderHour: p.reminderHour,
            reminderMinute: p.reminderMinute,
          );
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
    const linuxDetails = LinuxNotificationDetails(defaultActionName: 'Open');
    const macosDetails = DarwinNotificationDetails();
    const windowsDetails = WindowsNotificationDetails();

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      linux: linuxDetails,
      macOS: macosDetails,
      windows: windowsDetails,
    );

    await _plugin.show(
      id: 0,
      title: 'Daily Bible Verse',
      body: verseText,
      notificationDetails: details,
    );
  }

  // ─── Permissions ────────────────────────────────────────────────────────────

  Future<bool> requestPermissions() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      if (granted != true) {
        debugPrint('POST_NOTIFICATIONS permission denied');
      }

      try {
        final exactGranted = await android.requestExactAlarmsPermission();
        if (exactGranted != true) {
          debugPrint('SCHEDULE_EXACT_ALARM permission denied');
        }
      } catch (e) {
        debugPrint('Exact alarm permission request failed: $e');
      }

      return granted == true;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      final iosGranted = await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return iosGranted ?? false;
    }

    final macos = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    if (macos != null) {
      final macosGranted = await macos.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return macosGranted ?? false;
    }

    // Desktop/web — no permission needed
    return true;
  }
}

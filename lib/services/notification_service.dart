import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:openbible/utils/daily_verse_io.dart'
    if (dart.library.html) 'package:openbible/utils/daily_verse_web_stub.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService _instance = NotificationService._();
  static NotificationService get instance => _instance;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'daily_verse_1';
  static const String _channelName = 'open_bible_daily_verse';
  static const String _channelDescription = 'Daily Bible Verse Notifications';

  static const int _dailyVerseNotificationId = 1001;

  static const String _enabledKey = 'notification_enabled';
  static const String _hourKey = 'notification_hour';
  static const String _minuteKey = 'notification_minute';

  bool _initialized = false;
  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation(DateTime.now().timeZoneName));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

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

  void _onNotificationResponse(NotificationResponse response) {}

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

  Future<void> setNotificationTime({required int hour, required int minute}) async {
    final box = await _getSettingsBox();
    await box.put(_hourKey, hour);
    await box.put(_minuteKey, minute);
  }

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

  Future<void> scheduleDailyVerseNotification({bool force = false}) async {
    if (!_initialized) await initialize();

    final enabled = await isNotificationEnabled();
    if (!enabled) return;

    if (!force && await isNotificationScheduled()) return;

    final verseText = await _loadDailyVerseText();
    final time = await getNotificationTime();

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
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

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    try {
      await _plugin.zonedSchedule(
        _dailyVerseNotificationId,
        'Daily Bible Verse',
        verseText,
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      final box = await _getSettingsBox();
      await box.put('notification_scheduled', true);
    } catch (_) {
      // zonedSchedule is only supported on Android, iOS, and macOS.
      // Linux and web platforms silently skip scheduled notifications.
      // Fallback: show immediately for unsupported platforms
      try {
        await _plugin.show(
          _dailyVerseNotificationId,
          'Daily Bible Verse',
          verseText,
          details,
        );
      } catch (_) {}
    }
  }

  Future<void> cancelDailyVerseNotification() async {
    try {
      await _plugin.cancel(_dailyVerseNotificationId);
      final box = await _getSettingsBox();
      await box.put('notification_scheduled', false);
    } catch (e) {
      debugPrint('Error cancelling notification: $e');
    }
  }

  Future<bool> isNotificationScheduled() async {
    final box = await _getSettingsBox();
    return box.get('notification_scheduled', defaultValue: false) as bool;
  }

  Future<void> rescheduleNotifications() async {
    final enabled = await isNotificationEnabled();
    if (!enabled) {
      if (await isNotificationScheduled()) {
        await cancelDailyVerseNotification();
      }
      return;
    }
    await scheduleDailyVerseNotification();
  }

  Future<void> showTestNotification() async {
    if (!_initialized) await initialize();

    final verseText = await _loadDailyVerseText();

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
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

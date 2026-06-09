import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AppStreakProvider extends ChangeNotifier implements WidgetsBindingObserver {
  int _currentStreak = 0;
  int _longestStreak = 0;
  DateTime? _lastActiveDate;
  Timer? _usageTimer;
  bool _pendingUsage = false;

  int get currentStreak => _currentStreak;
  int get longestStreak => _longestStreak;

  Future<void> load() async {
    WidgetsBinding.instance.addObserver(this);
    await _migrateLegacyStreak();
    await _loadStreak();
  }

  Future<void> _migrateLegacyStreak() async {
    final oldBox = await Hive.openBox('reading_streak');
    final newBox = await Hive.openBox('app_streak');

    final oldStreak = oldBox.get('streak') as int?;
    final oldLongest = oldBox.get('longestStreak') as int?;
    final oldDate = oldBox.get('lastReadDate') as String?;

    if (newBox.get('streak') == null && oldStreak != null) {
      await newBox.put('streak', oldStreak);
      await newBox.put('longestStreak', oldLongest ?? oldStreak);
      await newBox.put('lastActiveDate', oldDate ?? '');
    }
  }

  Future<void> _loadStreak() async {
    final box = await Hive.openBox('app_streak');
    _currentStreak = box.get('streak') as int? ?? 0;
    _longestStreak = box.get('longestStreak') as int? ?? 0;
    final lastDate = box.get('lastActiveDate') as String?;
    if (lastDate != null && lastDate.isNotEmpty) {
      _lastActiveDate = DateTime.parse(lastDate);
    }
  }

  Future<void> _saveStreak() async {
    final box = await Hive.openBox('app_streak');
    await box.put('streak', _currentStreak);
    await box.put('longestStreak', _longestStreak);
    await box.put(
      'lastActiveDate',
      _lastActiveDate?.toIso8601String().substring(0, 10) ?? '',
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startUsageTimer();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _cancelUsageTimer();
    }
  }

  void _startUsageTimer() {
    _pendingUsage = true;
    _usageTimer?.cancel();
    _usageTimer = Timer(const Duration(seconds: 5), () {
      if (_pendingUsage) {
        _recordAppUsage();
      }
    });
  }

  void _cancelUsageTimer() {
    _pendingUsage = false;
    _usageTimer?.cancel();
  }

  void _recordAppUsage() {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    if (_lastActiveDate == todayDate) {
      return;
    }

    final yesterdayDate = todayDate.subtract(const Duration(days: 1));

    if (_lastActiveDate == yesterdayDate) {
      _currentStreak++;
    } else if (_lastActiveDate == null || _lastActiveDate!.isBefore(yesterdayDate)) {
      _currentStreak = 1;
    }

    if (_currentStreak > _longestStreak) {
      _longestStreak = _currentStreak;
    }

    _lastActiveDate = todayDate;
    _saveStreak();
    notifyListeners();
  }

  @override
  void dispose() {
    _cancelUsageTimer();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:openbible/database/app_database.dart';

class AppStreakProvider extends ChangeNotifier with WidgetsBindingObserver {
  int _currentStreak = 0;
  int _longestStreak = 0;
  DateTime? _lastActiveDate;
  Timer? _usageTimer;
  bool _pendingUsage = false;

  int get currentStreak => _currentStreak;
  int get longestStreak => _longestStreak;

  AppDatabase get _db => AppDatabase.instance;

  Future<void> load() async {
    WidgetsBinding.instance.addObserver(this);
    await _loadStreak();
    _startUsageTimer();
  }

  Future<void> _loadStreak() async {
    final record = await _db.getStreak('app_streak');
    if (record != null) {
      _currentStreak = record.currentStreak;
      _longestStreak = record.longestStreak;
      if (record.lastActiveDate != null && record.lastActiveDate!.isNotEmpty) {
        _lastActiveDate = DateTime.tryParse(record.lastActiveDate!);
      }
    }
  }

  Future<void> _saveStreak() async {
    final dateStr =
        _lastActiveDate?.toIso8601String().substring(0, 10) ?? '';
    await _db.saveStreak(
      'app_streak',
      _currentStreak,
      _longestStreak,
      dateStr,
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
    } else if (_lastActiveDate == null ||
        _lastActiveDate!.isBefore(yesterdayDate)) {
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
    WidgetsBinding.instance.removeObserver(this);
    _cancelUsageTimer();
    super.dispose();
  }
}

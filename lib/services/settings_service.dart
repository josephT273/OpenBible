import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/repositories/persistence_contracts.dart';

/// Centralized settings service backed by SQLite (Drift `UserSettings` table)
/// with a synchronous in-memory cache for immediate zero-latency reads.
class SettingsService {
  static final SettingsService _instance = SettingsService._internal();
  factory SettingsService() => _instance;
  SettingsService._internal();

  static SettingsService get instance => _instance;

  final Map<String, dynamic> _cache = {};
  bool _initialized = false;
  bool get isInitialized => _initialized;
  SettingsStore? _storeOverride;

  SettingsStore get _db => _storeOverride ?? AppDatabase.instance;

  void setStoreForTesting(SettingsStore? store) {
    _storeOverride = store;
  }

  /// Initializes the in-memory cache from the SQLite database.
  Future<void> init() async {
    if (_initialized) return;
    try {
      final rows = await _db.getAllSettings();
      _cache.clear();
      for (final entry in rows.entries) {
        _cache[entry.key] = _parseStoredValue(entry.value);
      }
      _initialized = true;
    } catch (e) {
      debugPrint('SettingsService.init error: $e');
      _initialized = true;
    }
  }

  /// Reloads all settings from SQLite into memory.
  Future<void> reload() async {
    _initialized = false;
    await init();
  }

  static dynamic _parseStoredValue(String raw) {
    if (raw == 'true') return true;
    if (raw == 'false') return false;
    if (raw.isEmpty) return '';

    // Try int
    final asInt = int.tryParse(raw);
    if (asInt != null && asInt.toString() == raw) return asInt;

    // Try JSON array or map
    if ((raw.startsWith('{') && raw.endsWith('}')) ||
        (raw.startsWith('[') && raw.endsWith(']'))) {
      try {
        return jsonDecode(raw);
      } catch (_) {}
    }

    // Try double
    final asDouble = double.tryParse(raw);
    if (asDouble != null && asDouble.toString() == raw) return asDouble;

    return raw;
  }

  static String _serializeValue(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is bool || value is num) return value.toString();
    try {
      return jsonEncode(value);
    } catch (_) {
      return value.toString();
    }
  }

  /// Synchronously retrieves a value from the cache.
  dynamic get(String key, {dynamic defaultValue}) {
    if (_cache.containsKey(key)) {
      return _cache[key] ?? defaultValue;
    }
    return defaultValue;
  }

  /// Typed String getter.
  String? getString(String key, [String? defaultValue]) {
    final val = get(key, defaultValue: defaultValue);
    return val?.toString() ?? defaultValue;
  }

  /// Typed bool getter.
  bool getBool(String key, [bool defaultValue = false]) {
    final val = get(key, defaultValue: defaultValue);
    if (val is bool) return val;
    if (val is String) {
      if (val.toLowerCase() == 'true') return true;
      if (val.toLowerCase() == 'false') return false;
    }
    return defaultValue;
  }

  /// Typed int getter.
  int getInt(String key, [int defaultValue = 0]) {
    final val = get(key, defaultValue: defaultValue);
    if (val is int) return val;
    if (val is num) return val.toInt();
    if (val is String) {
      return int.tryParse(val) ?? defaultValue;
    }
    return defaultValue;
  }

  /// Typed double getter.
  double getDouble(String key, [double defaultValue = 0.0]) {
    final val = get(key, defaultValue: defaultValue);
    if (val is double) return val;
    if (val is num) return val.toDouble();
    if (val is String) {
      return double.tryParse(val) ?? defaultValue;
    }
    return defaultValue;
  }

  /// Typed JSON / Map / List getter.
  dynamic getJson(String key, [dynamic defaultValue]) {
    final val = get(key, defaultValue: defaultValue);
    return val ?? defaultValue;
  }

  /// Synchronously updates in-memory cache and asynchronously persists to SQLite.
  Future<void> put(String key, dynamic value) async {
    _cache[key] = value;
    final serialized = _serializeValue(value);
    await _db.setSetting(key, serialized);
  }

  /// Alias for [put]
  Future<void> set(String key, dynamic value) => put(key, value);

  /// Synchronously removes from cache and asynchronously deletes from SQLite.
  Future<void> delete(String key) async {
    _cache.remove(key);
    await _db.deleteSetting(key);
  }

  /// Alias for [delete]
  Future<void> remove(String key) => delete(key);

  /// Checks if a key exists in cache.
  bool containsKey(String key) => _cache.containsKey(key);

  /// All keys currently present in cache.
  Iterable<String> get keys => _cache.keys;

  /// Clears cache (useful for testing or full reset).
  void clearCache() => _cache.clear();
}

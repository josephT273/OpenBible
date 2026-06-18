import 'package:hive_flutter/hive_flutter.dart';

class DatabaseRegistryService {
  static final DatabaseRegistryService _instance = DatabaseRegistryService._();
  factory DatabaseRegistryService() => _instance;
  DatabaseRegistryService._();

  static const _boxName = 'database_registry';

  late Box _box;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _box = await Hive.openBox(_boxName);
    _initialized = true;
  }

  bool isInstalled(String name) {
    return _box.get('installed_$name', defaultValue: false) as bool;
  }

  void markInstalled(String name) {
    _box.put('installed_$name', true);
  }

  void markRemoved(String name) {
    _box.delete('installed_$name');
  }

  List<String> getMissing(List<String> required) {
    return required.where((name) => !isInstalled(name)).toList();
  }
}

import 'package:openbible/database/app_database.dart';
import 'package:openbible/repositories/persistence_contracts.dart';

class DatabaseRegistryService {
  static final DatabaseRegistryService _instance = DatabaseRegistryService._();
  factory DatabaseRegistryService() => _instance;
  DatabaseRegistryService._();

  final Set<String> _installed = {};
  bool _initialized = false;
  InstalledDatabaseStore? _storeOverride;

  InstalledDatabaseStore get _db => _storeOverride ?? AppDatabase.instance;

  void setStoreForTesting(InstalledDatabaseStore? store) {
    _storeOverride = store;
  }

  Future<void> init() async {
    if (_initialized) return;
    try {
      final list = await _db.getInstalledDatabases();
      _installed.clear();
      _installed.addAll(list);
      _initialized = true;
    } catch (_) {
      _initialized = true;
    }
  }

  bool isInstalled(String name) {
    return _installed.contains(name);
  }

  void markInstalled(String name) {
    _installed.add(name);
    _db.addInstalledDatabase(name);
  }

  void markRemoved(String name) {
    _installed.remove(name);
    _db.removeInstalledDatabase(name);
  }

  List<String> getMissing(List<String> required) {
    return required.where((name) => !isInstalled(name)).toList();
  }
}

// Stub for web where sqlite3 dart:ffi is not supported.

typedef ResultSet = List<Map<String, dynamic>>;

class Database {
  void close() {}
  List<Map<String, dynamic>> select(String query, [List<Object?> params = const []]) => [];
}

class Sqlite3 {
  Database open(String path) {
    throw UnsupportedError('sqlite3.open not supported on web');
  }
}

final sqlite3 = Sqlite3();

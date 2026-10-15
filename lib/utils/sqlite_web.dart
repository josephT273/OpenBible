// Stub for web where sqlite3 dart:ffi is not supported.

typedef ResultSet = List<Map<String, dynamic>>;

enum OpenMode {
  readOnly,
  readWrite,
  readWriteCreate,
}

class PreparedStatement {
  List<Map<String, dynamic>> select([List<Object?> params = const []]) => [];
  void execute([List<Object?> params = const []]) {}
  void dispose() {}
}

class Database {
  void close() {}
  void execute(String sql, [List<Object?> params = const []]) {}
  List<Map<String, dynamic>> select(String query, [List<Object?> params = const []]) => [];
  PreparedStatement prepare(String sql) => PreparedStatement();
}

class Sqlite3 {
  Database open(String path, {OpenMode mode = OpenMode.readWriteCreate, String? mutex}) {
    throw UnsupportedError('sqlite3.open not supported on web');
  }
}

final sqlite3 = Sqlite3();

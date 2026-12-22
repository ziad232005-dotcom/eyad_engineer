import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Opens the local SQLite database and creates its tables on first run.
class LocalDatabase {
  static const _version = 1;

  static const _today = "TEXT NOT NULL DEFAULT (date('now', 'localtime'))";

  static const _schema = [
    '''
    CREATE TABLE works (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      date $_today,
      description TEXT NOT NULL DEFAULT '',
      qty REAL NOT NULL DEFAULT 0,
      price REAL NOT NULL DEFAULT 0,
      total REAL NOT NULL DEFAULT 0,
      note TEXT NOT NULL DEFAULT '',
      name TEXT NOT NULL,
      source TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE payments (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      date $_today,
      amount REAL NOT NULL DEFAULT 0,
      note TEXT NOT NULL DEFAULT '',
      name TEXT NOT NULL,
      source TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE workers (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      date $_today,
      name TEXT NOT NULL,
      source TEXT NOT NULL,
      category TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE suppliers (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      date $_today,
      name TEXT NOT NULL,
      category TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE companies (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      date $_today,
      name TEXT NOT NULL
    )
    ''',
  ];

  static Future<Database> open(String path) {
    sqfliteFfiInit();

    return databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _version,
        onCreate: (db, version) async {
          for (final statement in _schema) {
            await db.execute(statement);
          }
        },
      ),
    );
  }
}

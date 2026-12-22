import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Opens the local SQLite database and creates its tables on first run.
class LocalDatabase {
  static const _version = 2;

  static const _today = "TEXT NOT NULL DEFAULT (date('now', 'localtime'))";

  static const _categoriesTable = '''
    CREATE TABLE categories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      source TEXT NOT NULL,
      name TEXT NOT NULL,
      UNIQUE (source, name)
    )
  ''';

  static const _defaultCategories = {
    'عمال': ['البنّاء', 'اللودر', 'العربيات', 'المياه', 'الجاز', 'الطقم'],
    'موردين': ['الطوب', 'السن', 'البودرة', 'الأسمنت'],
  };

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

  static Future<void> _createCategories(Database db) async {
    await db.execute(_categoriesTable);

    for (final entry in _defaultCategories.entries) {
      for (final name in entry.value) {
        await db.insert('categories', {'source': entry.key, 'name': name});
      }
    }
  }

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
          await _createCategories(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) await _createCategories(db);
        },
      ),
    );
  }
}

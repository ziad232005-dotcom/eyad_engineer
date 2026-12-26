import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../utils/crew.dart';
import '../utils/retention.dart';

/// Opens the encrypted local database and creates its tables on first run.
class LocalDatabase {
  static const _version = 9;

  static const _now = "TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))";
  static const _today = "TEXT NOT NULL DEFAULT (date('now', 'localtime'))";

  static const _defaultCategories = {
    'عمال': ['البنّاء', 'اللودر', 'العربيات', 'المياه', 'الجاز', 'الطقم'],
    'موردين': ['الطوب', 'السن', 'البودرة', 'الأسمنت'],
  };

  static const _schema = [
    '''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT NOT NULL UNIQUE COLLATE NOCASE,
      password_hash TEXT NOT NULL,
      role TEXT NOT NULL,
      failed_attempts INTEGER NOT NULL DEFAULT 0,
      locked_until TEXT
    )
    ''',
    '''
    CREATE TABLE audit_log (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      at $_now,
      username TEXT NOT NULL,
      action TEXT NOT NULL,
      details TEXT NOT NULL DEFAULT ''
    )
    ''',
    '''
    CREATE TABLE categories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      source TEXT NOT NULL,
      name TEXT NOT NULL,
      UNIQUE (source, name)
    )
    ''',
    '''
    CREATE TABLE works (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      date $_today,
      description TEXT NOT NULL DEFAULT '',
      qty REAL NOT NULL CHECK (qty > 0),
      price REAL NOT NULL CHECK (price > 0),
      total REAL NOT NULL,
      note TEXT NOT NULL DEFAULT '',
      name TEXT NOT NULL,
      source TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE payments (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      date $_today,
      amount REAL NOT NULL CHECK (amount > 0),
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

  // Added in version 2. A null project means "not tied to a project".
  static const _projectSchema = [
    '''
    CREATE TABLE projects (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE
    )
    ''',
    '''
    CREATE TABLE expenses (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      date TEXT NOT NULL,
      amount REAL NOT NULL CHECK (amount > 0),
      note TEXT NOT NULL,
      project_id INTEGER
    )
    ''',
    'ALTER TABLE works ADD COLUMN project_id INTEGER',
    'ALTER TABLE payments ADD COLUMN project_id INTEGER',
  ];

  // Added in version 3.
  static const _contactColumns = [
    'phone',
    'transfer_method',
    'transfer_number',
  ];

  // Added in version 4.
  static const _version4Schema = [
    'ALTER TABLE projects ADD COLUMN budget REAL NOT NULL DEFAULT 0',
    'ALTER TABLE workers ADD COLUMN daily_wage REAL NOT NULL DEFAULT 0',
    'ALTER TABLE workers ADD COLUMN opening_balance REAL NOT NULL DEFAULT 0',
    'ALTER TABLE suppliers ADD COLUMN opening_balance REAL NOT NULL DEFAULT 0',
    'ALTER TABLE companies ADD COLUMN opening_balance REAL NOT NULL DEFAULT 0',
    "ALTER TABLE workers ADD COLUMN due_date TEXT NOT NULL DEFAULT ''",
    "ALTER TABLE suppliers ADD COLUMN due_date TEXT NOT NULL DEFAULT ''",
    "ALTER TABLE companies ADD COLUMN due_date TEXT NOT NULL DEFAULT ''",
    '''
    CREATE TABLE attachments (
      payment_id INTEGER PRIMARY KEY,
      image BLOB NOT NULL
    )
    ''',
    '''
    CREATE TABLE materials (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      date TEXT NOT NULL,
      name TEXT NOT NULL,
      unit TEXT NOT NULL,
      qty REAL NOT NULL CHECK (qty > 0),
      incoming INTEGER NOT NULL,
      project_id INTEGER,
      note TEXT NOT NULL DEFAULT ''
    )
    ''',
  ];

  // Added in version 5. A null factor means a plain "quantity × price" line.
  static const _version5Schema = [
    'ALTER TABLE works ADD COLUMN factor REAL',
    'ALTER TABLE works ADD COLUMN admin_fee REAL NOT NULL DEFAULT 0',
  ];

  // Added in version 6.
  static const _version6Schema =
      'ALTER TABLE works ADD COLUMN retention REAL NOT NULL DEFAULT 0';

  // Added in version 7. Used in the first site's file only.
  static const _version7Schema = '''
    CREATE TABLE sites (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE
    )
  ''';

  // Added in version 8. The supplier's work line a delivery came from.
  static const _version8Schema =
      'ALTER TABLE materials ADD COLUMN work_id INTEGER';

  // Added in version 9. `blank` names the cells a line left empty in the sheet
  // it came from; `mix` is what a thousand bricks take.
  static const _version9Schema = [
    "ALTER TABLE works ADD COLUMN blank TEXT NOT NULL DEFAULT ''",
    "ALTER TABLE payments ADD COLUMN blank TEXT NOT NULL DEFAULT ''",
    '''
    CREATE TABLE mix (
      name TEXT PRIMARY KEY,
      qty REAL NOT NULL CHECK (qty > 0)
    )
    ''',
  ];

  /// The site the records entered before version 7 belong to.
  static const _firstSiteName = 'أكتوبر غرب المطار';

  /// [hexKey] is the 256-bit encryption key as 64 hex characters.
  static Future<Database> open(String path, {required String hexKey}) {
    sqfliteFfiInit();

    return databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _version,
        onConfigure: (db) => _unlock(db, hexKey),
        onCreate: (db, version) async {
          for (final statement in _schema) {
            await db.execute(statement);
          }
          await _addProjects(db);
          await _addContacts(db);
          await _upgradeToVersion4(db);
          await _upgradeToVersion5(db);
          await _upgradeToVersion6(db);
          await _upgradeToVersion7(db);
          await db.execute(_version8Schema);
          await _upgradeToVersion9(db);
          await _insertDefaultCategories(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) await _addProjects(db);
          if (oldVersion < 3) await _addContacts(db);
          if (oldVersion < 4) await _upgradeToVersion4(db);
          if (oldVersion < 5) await _upgradeToVersion5(db);
          if (oldVersion < 6) await _upgradeToVersion6(db);
          if (oldVersion < 7) await _upgradeToVersion7(db);
          if (oldVersion < 8) await db.execute(_version8Schema);
          if (oldVersion < 9) await _upgradeToVersion9(db);
        },
      ),
    );
  }

  static Future<void> _unlock(Database db, String hexKey) async {
    // A plain SQLite build ignores PRAGMA key, which would silently leave the
    // file unencrypted, so refuse to continue without the cipher.
    final cipher = await db.rawQuery('PRAGMA cipher');
    if (cipher.isEmpty) {
      throw StateError('Database encryption is not available in this build');
    }

    await db.execute('PRAGMA key = "x\'$hexKey\'"');
  }

  static Future<void> _addProjects(Database db) async {
    for (final statement in _projectSchema) {
      await db.execute(statement);
    }
  }

  static Future<void> _addContacts(Database db) async {
    for (final table in ['workers', 'suppliers', 'companies']) {
      for (final column in _contactColumns) {
        await db.execute(
          "ALTER TABLE $table ADD COLUMN $column TEXT NOT NULL DEFAULT ''",
        );
      }
    }
  }

  static Future<void> _upgradeToVersion4(Database db) async {
    for (final statement in _version4Schema) {
      await db.execute(statement);
    }
  }

  static Future<void> _upgradeToVersion5(Database db) async {
    for (final statement in _version5Schema) {
      await db.execute(statement);
    }

    // Crew lines imported before kept their columns as text in the note.
    final works = await db.query('works', where: "source = 'عمال'");
    for (final work in works) {
      final columns = crewColumnsFromNote(work['note'] as String);
      if (columns == null) continue;
      await db.update(
        'works',
        columns,
        where: 'id = ?',
        whereArgs: [work['id']],
      );
    }
  }

  static Future<void> _upgradeToVersion6(Database db) async {
    await db.execute(_version6Schema);

    // Lines imported before kept the retention as text in the note.
    final works = await db.query('works', where: "source = 'عمال'");
    for (final work in works) {
      final columns = retentionFromNote(work['note'] as String);
      if (columns == null) continue;
      await db.update(
        'works',
        columns,
        where: 'id = ?',
        whereArgs: [work['id']],
      );
    }
  }

  static Future<void> _upgradeToVersion7(Database db) async {
    await db.execute(_version7Schema);
    await db.insert('sites', {'name': _firstSiteName});
  }

  static Future<void> _upgradeToVersion9(Database db) async {
    for (final statement in _version9Schema) {
      await db.execute(statement);
    }

    // Lines imported before said in the note that the sheet had no date.
    const marker = 'من غير تاريخ في الشيت';
    await db.execute(
      'UPDATE works SET blank = ?, '
      "note = TRIM(REPLACE(REPLACE(note, ?, ''), ?, '')) "
      'WHERE note LIKE ?',
      ['date', ' - $marker', marker, '%$marker%'],
    );
  }

  static Future<void> _insertDefaultCategories(Database db) async {
    for (final entry in _defaultCategories.entries) {
      for (final name in entry.value) {
        await db.insert('categories', {'source': entry.key, 'name': name});
      }
    }
  }
}

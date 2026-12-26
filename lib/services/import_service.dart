import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../security/permissions.dart';
import '../utils/import_data.dart';
import 'audit_log.dart';
import 'database.dart';

/// Adds the workers and suppliers of an import file, with their records.
class ImportService {
  static const _tables = {'عمال': 'workers', 'موردين': 'suppliers'};

  static Set<String> get sources => _tables.keys.toSet();

  /// The names in [people] that the app already has.
  static Future<List<String>> existingNames(List<ImportedPerson> people) async {
    final db = await AppDatabase.instance;

    return [
      for (final person in people)
        if ((await db.query(
          _tables[person.source]!,
          where: 'name = ?',
          whereArgs: [person.name],
          limit: 1,
        )).isNotEmpty)
          person.name,
    ];
  }

  /// Stores everything or nothing. Names already in the app are not added
  /// again, so importing the same file twice does not repeat any record; their
  /// records that have no site yet get the one in the file.
  static Future<int> importPeople(List<ImportedPerson> people) async {
    Session.require(Permission.manageUsers);

    final db = await AppDatabase.instance;
    var added = 0;
    await db.transaction((txn) async {
      for (final person in people) {
        final table = _tables[person.source]!;
        final existing = await txn.query(
          table,
          where: 'name = ?',
          whereArgs: [person.name],
          limit: 1,
        );
        final owner = {'name': person.name, 'source': person.source};
        final siteId = await _siteId(txn, person.site);

        if (existing.isNotEmpty) {
          if (siteId != null) await _placeOnSite(txn, owner, siteId);
          continue;
        }

        final category = {'source': person.source, 'name': person.category};
        final known = await txn.query(
          'categories',
          where: 'source = ? AND name = ?',
          whereArgs: [person.source, person.category],
          limit: 1,
        );
        if (known.isEmpty) await txn.insert('categories', category);

        await txn.insert(table, {
          'name': person.name,
          'category': person.category,
          'opening_balance': person.openingBalance,
          if (table == 'workers') 'source': person.source,
        });

        for (final work in person.works) {
          await txn.insert('works', {...work, ...owner, 'project_id': siteId});
        }
        for (final payment in person.payments) {
          await txn.insert('payments', {
            ...payment,
            ...owner,
            'project_id': siteId,
          });
        }
        added++;
      }
      await AuditLog.write(txn, 'استيراد بيانات', 'عدد الأسماء: $added');
    });
    return added;
  }

  /// The site called [name], created when it is new. Null when there is none.
  static Future<Object?> _siteId(DatabaseExecutor db, String? name) async {
    if (name == null) return null;

    final rows = await db.query(
      'projects',
      where: 'name = ?',
      whereArgs: [name],
    );
    return rows.isEmpty
        ? db.insert('projects', {'name': name})
        : rows.first['id'];
  }

  static Future<void> _placeOnSite(
    DatabaseExecutor db,
    Map<String, String> owner,
    Object siteId,
  ) async {
    for (final table in ['works', 'payments']) {
      await db.update(
        table,
        {'project_id': siteId},
        where: 'name = ? AND source = ? AND project_id IS NULL',
        whereArgs: [owner['name'], owner['source']],
      );
    }
  }
}

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../security/permissions.dart';
import '../utils/import_data.dart';
import '../utils/mason.dart';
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

  /// Whether importing replaces what the app holds for [person]. The builders'
  /// accounts have to read exactly as their sheets, so theirs are replaced.
  static bool replaces(ImportedPerson person) =>
      person.category == masonCategory;

  /// Stores everything or nothing in the open site. Other names it already has
  /// are skipped, so importing the same file twice does not repeat any record.
  static Future<int> importPeople(List<ImportedPerson> people) async {
    Session.require(Permission.manageUsers);

    final db = await AppDatabase.instance;
    var added = 0;
    var replaced = 0;
    await db.transaction((txn) async {
      for (final person in people) {
        final table = _tables[person.source]!;
        final existing = await txn.query(
          table,
          where: 'name = ?',
          whereArgs: [person.name],
          limit: 1,
        );
        if (existing.isNotEmpty) {
          if (!replaces(person) || !await _removeRecords(txn, person)) {
            continue;
          }
          await txn.update(
            table,
            {
              'category': person.category,
              'opening_balance': person.openingBalance,
            },
            where: 'name = ?',
            whereArgs: [person.name],
          );
          replaced++;
        } else {
          await txn.insert(table, {
            'name': person.name,
            'category': person.category,
            'opening_balance': person.openingBalance,
            if (table == 'workers') 'source': person.source,
          });
          added++;
        }

        final category = {'source': person.source, 'name': person.category};
        final known = await txn.query(
          'categories',
          where: 'source = ? AND name = ?',
          whereArgs: [person.source, person.category],
          limit: 1,
        );
        if (known.isEmpty) await txn.insert('categories', category);

        final owner = {'name': person.name, 'source': person.source};
        for (final work in person.works) {
          await txn.insert('works', {...work, ...owner});
        }
        for (final payment in person.payments) {
          await txn.insert('payments', {...payment, ...owner});
        }
      }
      await AuditLog.write(
        txn,
        'استيراد بيانات',
        'أسماء جديدة: $added، اتبدلت: $replaced',
      );
    });
    return added + replaced;
  }

  /// Clears the work and payments of [person]. Returns false, changing nothing,
  /// when a transfer picture is attached, which the file could not bring back.
  static Future<bool> _removeRecords(
    DatabaseExecutor db,
    ImportedPerson person,
  ) async {
    const owner = 'name = ? AND source = ?';
    final args = [person.name, person.source];
    final pictures = await db.query(
      'attachments',
      columns: ['payment_id'],
      where: 'payment_id IN (SELECT id FROM payments WHERE $owner)',
      whereArgs: args,
      limit: 1,
    );
    if (pictures.isNotEmpty) return false;

    await db.delete('works', where: owner, whereArgs: args);
    await db.delete('payments', where: owner, whereArgs: args);
    return true;
  }
}

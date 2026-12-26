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

  /// Stores everything or nothing in the open site. Names it already has get
  /// no new records, so importing the same file twice does not repeat any;
  /// their lines only learn how the sheet shows them.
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
        if (existing.isNotEmpty) {
          await _matchSheet(txn, person);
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

        final owner = {'name': person.name, 'source': person.source};
        for (final work in person.works) {
          await txn.insert('works', {...work, ...owner});
        }
        for (final payment in person.payments) {
          await txn.insert('payments', {...payment, ...owner});
        }
        added++;
      }
      await AuditLog.write(txn, 'استيراد بيانات', 'عدد الأسماء: $added');
    });
    return added;
  }

  static Future<void> _matchSheet(
    DatabaseExecutor db,
    ImportedPerson person,
  ) async {
    Future<void> mark(
      String table,
      List<Map<String, Object?>> rows,
      List<String> match,
    ) async {
      for (final row in rows) {
        // A builder's lines show their quantity and price as the sheet does,
        // even where those do not multiply to the total.
        final changes = {
          if (row['blank'] != null) 'blank': row['blank'],
          if (table == 'works' && person.category == masonCategory)
            for (final column in const ['qty', 'price', 'factor', 'note'])
              column: row[column],
        };
        if (changes.isEmpty) continue;
        await db.update(
          table,
          changes,
          where: [
            'name = ?',
            'source = ?',
            for (final column in match) '$column = ?',
          ].join(' AND '),
          whereArgs: [
            person.name,
            person.source,
            for (final column in match) row[column],
          ],
        );
      }
    }

    await mark('works', person.works, ['date', 'description', 'total']);
    await mark('payments', person.payments, ['date', 'amount', 'note']);
  }
}

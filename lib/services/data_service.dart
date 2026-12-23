import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../security/permissions.dart';
import 'audit_log.dart';
import 'database.dart';

/// A rejected change, with a message that can be shown to the user.
class DataError implements Exception {
  const DataError(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Data access for the screens. Every call checks the user's permissions here,
/// so hiding a button is never the only protection.
class DataService {
  static const _companies = 'شركات';

  /// How general expenses appear in the cash box.
  static const expensesLabel = 'مصروفات';

  // Categories

  static Future<List<String>> getCategories(String source) async {
    Session.require(Permission.recordWork);

    final db = await AppDatabase.instance;
    final rows = await db.query(
      'categories',
      where: 'source = ?',
      whereArgs: [source],
      orderBy: 'id',
    );
    return [for (final row in rows) row['name'] as String];
  }

  static Future<void> addCategory(String source, String name) async {
    Session.require(Permission.manageLists);

    final db = await AppDatabase.instance;
    await db.insert('categories', {
      'source': source,
      'name': name,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    await AuditLog.write(db, 'إضافة قسم', '$source: $name');
  }

  static Future<void> deleteCategory(String source, String name) async {
    Session.require(Permission.deleteRecords);

    final db = await AppDatabase.instance;
    final table = source == 'عمال' ? 'workers' : 'suppliers';
    final people = await db.query(
      table,
      where: 'category = ?',
      whereArgs: [name],
      limit: 1,
    );
    if (people.isNotEmpty) {
      throw const DataError('القسم فيه أسماء، احذفهم الأول');
    }

    await db.delete(
      'categories',
      where: 'source = ? AND name = ?',
      whereArgs: [source, name],
    );
    await AuditLog.write(db, 'حذف قسم', '$source: $name');
  }

  // Works

  static Future<bool> addWork(Map data) {
    _requireSource(data['source'] as String, Permission.recordWork);
    return _insert('works', _workRow(data));
  }

  static Future<bool> updateWork(int id, Map data) {
    _requireSource(data['source'] as String, Permission.editRecords);
    return _update('works', id, _workRow(data));
  }

  static Future<List<Map<String, Object?>>> getWorks() =>
      _getRecords('works', Permission.recordWork);

  static Future<bool> deleteWork(int id) => _delete('works', id);

  // Payments

  static Future<bool> addPayment(Map data) {
    Session.require(Permission.recordPayments);
    return _insert('payments', Map<String, Object?>.from(data));
  }

  static Future<bool> updatePayment(int id, Map data) {
    Session.require(Permission.editRecords);
    return _update('payments', id, Map<String, Object?>.from(data));
  }

  static Future<List<Map<String, Object?>>> getPayments() =>
      _getRecords('payments', Permission.recordPayments);

  static Future<List<Map<String, dynamic>>> getCash() async {
    Session.require(Permission.viewFinance);

    final db = await AppDatabase.instance;
    final payments = await db.query('payments');
    final expenses = await db.query('expenses');

    return [
      ...payments,
      for (final expense in expenses)
        {...expense, 'source': expensesLabel, 'name': '-'},
    ]..sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));
  }

  static Future<bool> deletePayment(int id) => _delete('payments', id);

  // Workers, suppliers and companies

  static Future<bool> addWorker(Map data) {
    Session.require(Permission.manageLists);
    return _insertPerson('workers', 'عمال', data);
  }

  static Future<List<Map<String, Object?>>> getWorkers() =>
      _getAll('workers', Permission.recordWork);

  static Future<bool> deleteWorker(int id) =>
      _deletePerson('workers', 'عمال', id);

  static Future<bool> addSupplier(Map data) {
    Session.require(Permission.manageLists);
    return _insertPerson('suppliers', 'موردين', data);
  }

  static Future<List<Map<String, Object?>>> getSuppliers() =>
      _getAll('suppliers', Permission.recordWork);

  static Future<bool> deleteSupplier(int id) =>
      _deletePerson('suppliers', 'موردين', id);

  static Future<bool> addCompany(Map data) {
    Session.require(Permission.manageLists);
    Session.require(Permission.viewCompanies);
    return _insertPerson('companies', _companies, data);
  }

  static Future<List<Map<String, Object?>>> getCompanies() =>
      _getAll('companies', Permission.viewCompanies);

  static Future<bool> deleteCompany(int id) =>
      _deletePerson('companies', _companies, id);

  // Projects

  static Future<List<Map<String, Object?>>> getProjects() =>
      _getAll('projects', Permission.recordWork);

  static Future<bool> addProject(String name) async {
    Session.require(Permission.manageLists);

    final db = await AppDatabase.instance;
    final existing = await db.query(
      'projects',
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );
    if (existing.isNotEmpty) throw const DataError('المشروع ده موجود بالفعل');

    return _insert('projects', {'name': name});
  }

  static Future<bool> deleteProject(int id) async {
    Session.require(Permission.deleteRecords);

    final db = await AppDatabase.instance;
    for (final table in ['works', 'payments', 'expenses']) {
      final linked = await db.query(
        table,
        where: 'project_id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (linked.isNotEmpty) {
        throw const DataError('المشروع عليه حسابات، مينفعش يتحذف');
      }
    }

    return _delete('projects', id);
  }

  static Future<void> renameProject(int id, String name) async {
    Session.require(Permission.editRecords);

    final db = await AppDatabase.instance;
    await db.transaction((txn) async {
      await _requireFreeName(txn, 'projects', name, id);
      await txn.update(
        'projects',
        {'name': name},
        where: 'id = ?',
        whereArgs: [id],
      );
      await AuditLog.write(txn, 'تعديل اسم', 'projects #$id -> $name');
    });
  }

  // General expenses

  static Future<List<Map<String, Object?>>> getExpenses() =>
      _getAll('expenses', Permission.viewFinance);

  static Future<bool> addExpense(Map<String, Object?> data) {
    Session.require(Permission.recordPayments);
    return _insert('expenses', data);
  }

  static Future<bool> updateExpense(int id, Map<String, Object?> data) {
    Session.require(Permission.editRecords);
    return _update('expenses', id, data);
  }

  static Future<bool> deleteExpense(int id) => _delete('expenses', id);

  /// Renames a worker, supplier or company together with all their records.
  static Future<void> renamePerson(String source, int id, String name) async {
    _requireSource(source, Permission.editRecords);
    final table = _personTable(source);

    final db = await AppDatabase.instance;
    await db.transaction((txn) async {
      final rows = await txn.query(table, where: 'id = ?', whereArgs: [id]);
      if (rows.isEmpty) return;
      await _requireFreeName(txn, table, name, id);

      final oldName = rows.first['name'];
      await txn.update(table, {'name': name}, where: 'id = ?', whereArgs: [id]);
      for (final records in ['works', 'payments']) {
        await txn.update(
          records,
          {'name': name},
          where: 'name = ? AND source = ?',
          whereArgs: [oldName, source],
        );
      }
      await AuditLog.write(txn, 'تعديل اسم', '$source: $oldName -> $name');
    });
  }

  // Contact and transfer details

  static Future<Map<String, Object?>?> getPerson(
    String source,
    String name,
  ) async {
    _requireSource(source, Permission.recordPayments);

    final db = await AppDatabase.instance;
    final rows = await db.query(
      _personTable(source),
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  /// Changing where money is sent is sensitive, so old and new are logged.
  static Future<void> updateContact(
    String source,
    int id, {
    required String phone,
    required String transferMethod,
    required String transferNumber,
  }) async {
    _requireSource(source, Permission.manageLists);
    final table = _personTable(source);
    final changes = {
      'phone': phone,
      'transfer_method': transferMethod,
      'transfer_number': transferNumber,
    };

    final db = await AppDatabase.instance;
    await db.transaction((txn) async {
      final before = await txn.query(table, where: 'id = ?', whereArgs: [id]);
      if (before.isEmpty) return;

      await txn.update(table, changes, where: 'id = ?', whereArgs: [id]);
      await AuditLog.write(
        txn,
        'تعديل بيانات التواصل',
        '$table #$id ${before.first} -> $changes',
      );
    });
  }

  // Helpers

  static String _personTable(String source) => switch (source) {
    'عمال' => 'workers',
    'موردين' => 'suppliers',
    _ => 'companies',
  };

  static Future<void> _requireFreeName(
    DatabaseExecutor db,
    String table,
    String name,
    int id,
  ) async {
    final taken = await db.query(
      table,
      where: 'name = ? AND id != ?',
      whereArgs: [name, id],
      limit: 1,
    );
    if (taken.isNotEmpty) throw const DataError('الاسم ده موجود بالفعل');
  }

  // Records are linked to a person by name, so names are unique per source and
  // a person with records cannot be removed.
  static Future<bool> _insertPerson(
    String table,
    String source,
    Map data,
  ) async {
    final db = await AppDatabase.instance;
    final existing = await db.query(
      table,
      where: 'name = ?',
      whereArgs: [data['name']],
      limit: 1,
    );
    if (existing.isNotEmpty) throw const DataError('الاسم ده موجود بالفعل');

    final row = Map<String, Object?>.from(data);
    if (table == 'workers') row['source'] = source;
    return _insert(table, row);
  }

  static Future<bool> _deletePerson(String table, String source, int id) async {
    Session.require(Permission.deleteRecords);

    final db = await AppDatabase.instance;
    final rows = await db.query(table, where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return false;

    for (final records in ['works', 'payments']) {
      final linked = await db.query(
        records,
        where: 'name = ? AND source = ?',
        whereArgs: [rows.first['name'], source],
        limit: 1,
      );
      if (linked.isNotEmpty) {
        throw const DataError('فيه حسابات على الاسم ده، احذفها الأول');
      }
    }

    return _delete(table, id);
  }

  static void _requireSource(String source, Permission permission) {
    Session.require(permission);
    if (source == _companies) Session.require(Permission.viewCompanies);
  }

  static Map<String, Object?> _workRow(Map data) {
    // The screens send "desc" but read "description".
    final row = Map<String, Object?>.from(data);
    row['description'] = row.remove('desc') ?? '';
    row['total'] = (row['qty'] as num) * (row['price'] as num);
    return row;
  }

  static Future<List<Map<String, Object?>>> _getAll(
    String table,
    Permission permission,
  ) async {
    Session.require(permission);

    final db = await AppDatabase.instance;
    final rows = await db.query(table, orderBy: 'id');
    if (Session.can(Permission.recordPayments)) return rows;

    // Phone and transfer numbers are hidden from restricted roles.
    const private = {'phone', 'transfer_method', 'transfer_number'};
    return [
      for (final row in rows)
        {...row}..removeWhere((column, _) => private.contains(column)),
    ];
  }

  /// Works and payments of companies are hidden from restricted roles.
  static Future<List<Map<String, Object?>>> _getRecords(
    String table,
    Permission permission,
  ) async {
    Session.require(permission);
    final allCompanies = Session.can(Permission.viewCompanies);

    final db = await AppDatabase.instance;
    return db.query(
      table,
      where: allCompanies ? null : 'source != ?',
      whereArgs: allCompanies ? null : [_companies],
      orderBy: 'id',
    );
  }

  static Future<bool> _insert(String table, Map<String, Object?> row) async {
    final db = await AppDatabase.instance;

    return db.transaction((txn) async {
      final id = await txn.insert(table, row);
      await AuditLog.write(txn, 'إضافة', '$table #$id $row');
      return true;
    });
  }

  static Future<bool> _update(
    String table,
    int id,
    Map<String, Object?> row,
  ) async {
    final db = await AppDatabase.instance;

    return db.transaction((txn) async {
      final before = await txn.query(table, where: 'id = ?', whereArgs: [id]);
      if (before.isEmpty) return false;

      await txn.update(table, row, where: 'id = ?', whereArgs: [id]);
      await AuditLog.write(txn, 'تعديل', '$table #$id ${before.first} -> $row');
      return true;
    });
  }

  static Future<bool> _delete(String table, int id) async {
    Session.require(Permission.deleteRecords);
    final db = await AppDatabase.instance;

    return db.transaction((txn) async {
      final before = await txn.query(table, where: 'id = ?', whereArgs: [id]);
      if (before.isEmpty) return false;

      await txn.delete(table, where: 'id = ?', whereArgs: [id]);
      await AuditLog.write(txn, 'حذف', '$table #$id ${before.first}');
      return true;
    });
  }
}

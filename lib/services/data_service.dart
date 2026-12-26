import 'dart:typed_data';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../security/permissions.dart';
import '../utils/format.dart';
import '../utils/mason.dart';
import '../utils/stock.dart';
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

  /// Description of a work row created by taking attendance.
  static const dailyWageLabel = 'يومية';

  static const _maxImageBytes = 5 * 1024 * 1024;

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

  /// A material delivered by a supplier also goes into the store.
  static Future<bool> addWork(Map data) async {
    _requireSource(data['source'] as String, Permission.recordWork);
    final row = _workRow(data);

    final db = await AppDatabase.instance;
    await db.transaction((txn) async {
      final id = await txn.insert('works', row);
      await AuditLog.write(txn, 'إضافة', 'works #$id $row');
      await _addToStock(txn, id, row);
    });
    return true;
  }

  /// The delivery made by this line, if any, follows the new quantity and date.
  static Future<bool> updateWork(int id, Map data) async {
    _requireSource(data['source'] as String, Permission.editRecords);
    // Once edited, every cell of the line is shown.
    final row = _workRow(data)..['blank'] = '';

    final db = await AppDatabase.instance;
    return db.transaction((txn) async {
      final before = await txn.query('works', where: 'id = ?', whereArgs: [id]);
      if (before.isEmpty) return false;

      await txn.update('works', row, where: 'id = ?', whereArgs: [id]);
      await txn.update(
        'materials',
        {'qty': row['qty'], if (row['date'] != null) 'date': row['date']},
        where: 'work_id = ?',
        whereArgs: [id],
      );
      await _requireDelivered(txn);
      await AuditLog.write(txn, 'تعديل', 'works #$id ${before.first} -> $row');
      return true;
    });
  }

  static Future<List<Map<String, Object?>>> getWorks() =>
      _getRecords('works', Permission.recordWork);

  static Future<bool> deleteWork(int id) async {
    Session.require(Permission.deleteRecords);

    final db = await AppDatabase.instance;
    return db.transaction((txn) async {
      final before = await txn.query('works', where: 'id = ?', whereArgs: [id]);
      if (before.isEmpty) return false;

      await txn.delete('works', where: 'id = ?', whereArgs: [id]);
      await txn.delete('materials', where: 'work_id = ?', whereArgs: [id]);
      await _requireDelivered(txn);
      await AuditLog.write(txn, 'حذف', 'works #$id ${before.first}');
      return true;
    });
  }

  /// Makes everything held on this person due.
  static Future<void> releaseRetention(String source, String name) async {
    _requireSource(source, Permission.editRecords);

    final db = await AppDatabase.instance;
    await db.transaction((txn) async {
      await txn.update(
        'works',
        {'retention': 0},
        where: 'name = ? AND source = ?',
        whereArgs: [name, source],
      );
      await AuditLog.write(txn, 'فك ضمان أعمال', '$source: $name');
    });
  }

  // Payments

  static Future<bool> addPayment(Map data) {
    Session.require(Permission.recordPayments);
    return _insert('payments', Map<String, Object?>.from(data));
  }

  static Future<bool> updatePayment(int id, Map data) {
    Session.require(Permission.editRecords);
    return _update('payments', id, {...data.cast(), 'blank': ''});
  }

  static Future<List<Map<String, Object?>>> getPayments() async {
    final payments = await _getRecords('payments', Permission.recordPayments);

    final db = await AppDatabase.instance;
    final attached = {
      for (final row in await db.query('attachments', columns: ['payment_id']))
        row['payment_id'],
    };
    return [
      for (final payment in payments)
        {...payment, 'proof': attached.contains(payment['id']) ? 'موجودة' : ''},
    ];
  }

  // Transfer pictures, kept inside the encrypted database.

  static Future<Uint8List?> getAttachment(int paymentId) async {
    Session.require(Permission.recordPayments);

    final db = await AppDatabase.instance;
    final rows = await db.query(
      'attachments',
      where: 'payment_id = ?',
      whereArgs: [paymentId],
    );
    return rows.isEmpty ? null : rows.first['image'] as Uint8List;
  }

  /// Replacing an existing picture needs the right to edit records.
  static Future<void> saveAttachment(int paymentId, Uint8List image) async {
    Session.require(Permission.recordPayments);
    if (image.length > _maxImageBytes) {
      throw const DataError('الصورة أكبر من 5 ميجا');
    }
    if (await getAttachment(paymentId) != null) {
      Session.require(Permission.editRecords);
    }

    final db = await AppDatabase.instance;
    await db.insert('attachments', {
      'payment_id': paymentId,
      'image': image,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    await AuditLog.write(db, 'إرفاق صورة تحويل', 'payments #$paymentId');
  }

  static Future<List<Map<String, dynamic>>> getCash() async {
    Session.require(Permission.viewFinance);

    final db = await AppDatabase.instance;
    final payments = await db.query('payments');
    final expenses = await db.query('expenses');

    return [
      ...payments.where((payment) => !isSheetDeduction(payment)),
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

  /// The category of a worker or supplier, empty for anyone else.
  static Future<String> getCategory(String source, String name) async {
    _requireSource(source, Permission.recordWork);
    if (source == _companies) return '';

    final db = await AppDatabase.instance;
    final rows = await db.query(
      _personTable(source),
      columns: ['category'],
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );
    return rows.isEmpty ? '' : rows.first['category'] as String;
  }

  /// Contact, transfer, opening balance, due date and daily wage. Changing
  /// where money is sent is sensitive, so old and new values are logged.
  static Future<void> updateAccount(
    String source,
    int id,
    Map<String, Object?> changes,
  ) async {
    _requireSource(source, Permission.manageLists);
    final table = _personTable(source);

    final db = await AppDatabase.instance;
    await db.transaction((txn) async {
      final before = await txn.query(table, where: 'id = ?', whereArgs: [id]);
      if (before.isEmpty) return;

      await txn.update(table, changes, where: 'id = ?', whereArgs: [id]);
      await AuditLog.write(
        txn,
        'تعديل بيانات الحساب',
        '$table #$id ${before.first} -> $changes',
      );
    });
  }

  /// One row per person with the opening balance as `total`, plus `due_date`.
  static Future<List<Map<String, Object?>>> getAccounts() async {
    Session.require(Permission.recordPayments);

    final db = await AppDatabase.instance;
    final tables = {
      'workers': 'عمال',
      'suppliers': 'موردين',
      if (Session.can(Permission.viewCompanies)) 'companies': _companies,
    };
    return [
      for (final MapEntry(key: table, value: source) in tables.entries)
        for (final person in await db.query(table))
          {
            'name': person['name'],
            'source': source,
            'total': person['opening_balance'],
            'due_date': person['due_date'],
          },
    ];
  }

  // Attendance

  /// Workers already recorded as present on [date].
  static Future<Set<String>> getPresent(String date) async {
    Session.require(Permission.recordWork);

    final db = await AppDatabase.instance;
    final rows = await db.query(
      'works',
      where: 'source = ? AND date = ? AND description = ?',
      whereArgs: ['عمال', date, dailyWageLabel],
    );
    return {for (final row in rows) row['name'] as String};
  }

  /// Adds one day of work for each worker not yet recorded on [date].
  /// Returns the workers skipped because they have no daily wage.
  static Future<List<String>> recordAttendance(
    String date,
    Iterable<String> names,
  ) async {
    Session.require(Permission.recordWork);
    final present = await getPresent(date);

    final db = await AppDatabase.instance;
    final withoutWage = <String>[];
    await db.transaction((txn) async {
      for (final name in names) {
        if (present.contains(name)) continue;

        final rows = await txn.query(
          'workers',
          where: 'name = ?',
          whereArgs: [name],
        );
        final wage = rows.isEmpty ? 0 : rows.first['daily_wage'] as num;
        if (wage <= 0) {
          withoutWage.add(name);
          continue;
        }

        await txn.insert('works', {
          'date': date,
          'description': dailyWageLabel,
          'qty': 1,
          'price': wage,
          'total': wage,
          'name': name,
          'source': 'عمال',
        });
        await AuditLog.write(txn, 'تسجيل حضور', '$name $date');
      }
    });
    return withoutWage;
  }

  // Materials

  static Future<List<Map<String, Object?>>> getMaterials() =>
      _getAll('materials', Permission.recordWork);

  static Future<void> addMaterial(Map<String, Object?> movement) async {
    Session.require(Permission.recordWork);

    final db = await AppDatabase.instance;
    await db.transaction((txn) async {
      final rows = await txn.query('materials');
      _requireStock([...rows, movement]);
      await txn.insert('materials', movement);
      await AuditLog.write(txn, 'حركة مخزن', '$movement');
    });
  }

  static Future<void> deleteMaterial(int id) async {
    Session.require(Permission.deleteRecords);

    final db = await AppDatabase.instance;
    final rows = await db.query('materials');
    if (rows.any((row) => row['id'] == id && row['work_id'] != null)) {
      throw const DataError('الوارد ده من حساب مورد، امسحه من حسابه');
    }
    _requireStock([
      for (final row in rows)
        if (row['id'] != id) row,
    ]);
    await _delete('materials', id);
  }

  static void _requireStock(List<Map<String, Object?>> movements) {
    if (stockBalances(movements).any((stock) => stock.qty < -0.0001)) {
      throw const DataError('الكمية في المخزن مش كفاية');
    }
  }

  static Future<void> _addToStock(
    DatabaseExecutor db,
    int workId,
    Map<String, Object?> work,
  ) async {
    if (work['source'] != 'موردين') return;

    final suppliers = await db.query(
      'suppliers',
      where: 'name = ?',
      whereArgs: [work['name']],
      limit: 1,
    );
    if (suppliers.isEmpty) return;

    final entry = stockEntry(
      category: suppliers.first['category'] as String,
      work: work,
      workId: workId,
      date: work['date'] as String? ?? today(),
    );
    if (entry != null) await db.insert('materials', entry);
  }

  /// Refuses a change to a delivery that was already taken out of the store.
  static Future<void> _requireDelivered(DatabaseExecutor db) async {
    final movements = await db.query('materials');
    if (stockBalances(movements).any((stock) => stock.qty < -0.0001)) {
      throw const DataError(
        'الخامة دي اتصرف منها من المخزن، امسح المنصرف الأول',
      );
    }
  }

  // What a thousand bricks take of each material.

  static Future<Map<String, double>> getMix() async {
    Session.require(Permission.recordWork);

    final db = await AppDatabase.instance;
    return {
      for (final row in await db.query('mix'))
        row['name'] as String: (row['qty'] as num).toDouble(),
    };
  }

  static Future<void> saveMix(Map<String, double> mix) async {
    Session.require(Permission.editRecords);

    final db = await AppDatabase.instance;
    await db.transaction((txn) async {
      await txn.delete('mix');
      for (final MapEntry(:key, :value) in mix.entries) {
        await txn.insert('mix', {'name': key, 'qty': value});
      }
      await AuditLog.write(txn, 'تعديل خلطة الطوب', '$mix');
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

    if (rows.first['opening_balance'] != 0) {
      throw const DataError('فيه رصيد افتتاحي على الاسم ده، صفره الأول');
    }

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
    final factor = row['factor'] as num? ?? 1;
    final adminFee = row['admin_fee'] as num? ?? 0;
    row['total'] =
        (row['qty'] as num) * factor * (row['price'] as num) + adminFee;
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

    // Contact and money details are hidden from restricted roles.
    const private = {
      'phone',
      'transfer_method',
      'transfer_number',
      'opening_balance',
      'due_date',
      'daily_wage',
      'budget',
    };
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
      if (table == 'payments') {
        await txn.delete(
          'attachments',
          where: 'payment_id = ?',
          whereArgs: [id],
        );
      }
      await AuditLog.write(txn, 'حذف', '$table #$id ${before.first}');
      return true;
    });
  }
}

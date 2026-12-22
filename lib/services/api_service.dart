import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'local_database.dart';

/// Data access for the screens, backed by a local SQLite database.
class ApiService {
  static const _fileName = 'eyad_engineer.db';

  static Future<Database>? _database;

  static Future<Database> get _db => _database ??= _open();

  static Future<Database> _open() async {
    final directory = await getApplicationSupportDirectory();

    return LocalDatabase.open(
      '${directory.path}${Platform.pathSeparator}$_fileName',
    );
  }

  static Future<bool> _insert(String table, Map<String, Object?> row) async {
    final db = await _db;
    return await db.insert(table, row) > 0;
  }

  static Future<bool> _delete(String table, int id) async {
    final db = await _db;
    return await db.delete(table, where: 'id = ?', whereArgs: [id]) > 0;
  }

  static Future<List<Map<String, Object?>>> _getAll(String table) async {
    final db = await _db;
    return db.query(table, orderBy: 'id');
  }

  // Categories

  static Future<List<String>> getCategories(String source) async {
    final db = await _db;
    final rows = await db.query(
      'categories',
      where: 'source = ?',
      whereArgs: [source],
      orderBy: 'id',
    );

    return [for (final row in rows) row['name'] as String];
  }

  static Future<void> addCategory(String source, String name) async {
    final db = await _db;
    await db.insert(
      'categories',
      {'source': source, 'name': name},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  static Future<void> deleteCategory(String source, String name) async {
    final db = await _db;
    await db.delete(
      'categories',
      where: 'source = ? AND name = ?',
      whereArgs: [source, name],
    );
  }

  // Works

  static Future<bool> addWork(Map data) {
    // The screens send "desc" but read "description".
    final row = Map<String, Object?>.from(data);
    row['description'] = row.remove('desc') ?? '';
    return _insert('works', row);
  }

  static Future<List> getWorks() => _getAll('works');

  static Future<bool> deleteWork(int id) => _delete('works', id);

  // Payments

  static Future<bool> addPayment(Map data) =>
      _insert('payments', Map<String, Object?>.from(data));

  static Future<List> getPayments() => _getAll('payments');

  static Future<List<Map<String, dynamic>>> getCash() async {
    final db = await _db;
    return db.query('payments', where: 'amount != 0', orderBy: 'id');
  }

  static Future<bool> deletePayment(int id) => _delete('payments', id);

  // Workers

  static Future<bool> addWorker(Map data) =>
      _insert('workers', Map<String, Object?>.from(data));

  static Future<List> getWorkers() => _getAll('workers');

  static Future<bool> deleteWorker(int id) => _delete('workers', id);

  // Suppliers

  static Future<bool> addSupplier(Map data) =>
      _insert('suppliers', Map<String, Object?>.from(data));

  static Future<List> getSuppliers() => _getAll('suppliers');

  static Future<bool> deleteSupplier(int id) => _delete('suppliers', id);

  // Companies

  static Future<bool> addCompany(Map data) =>
      _insert('companies', Map<String, Object?>.from(data));

  static Future<List> getCompanies() => _getAll('companies');

  static Future<bool> deleteCompany(int id) => _delete('companies', id);
}

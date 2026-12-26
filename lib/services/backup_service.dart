import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../security/permissions.dart';
import 'audit_log.dart';
import 'auth_service.dart';
import 'database.dart';
import 'site_service.dart';

/// Backups are encrypted with a password chosen by the manager, so they can be
/// restored on another computer. One backup is a `.eyadbackup` file, with a
/// `.eyadsite` file beside it for every other site.
class BackupService {
  static const _storage = FlutterSecureStorage();
  static const _passwordKey = 'auto_backup_password';
  static const _autoPrefix = 'auto-';
  static const _keptAutoBackups = 10;

  static bool _running = false;

  static Future<Directory> _folder() async {
    final documents = await getApplicationDocumentsDirectory();
    return Directory('${documents.path}${Platform.pathSeparator}EyadBackups')
        .create(recursive: true);
  }

  /// Newest first.
  static Future<List<File>> backups() async {
    Session.require(Permission.manageUsers);
    return _files();
  }

  static Future<String> create(String password) async {
    Session.require(Permission.manageUsers);
    _checkPassword(password);
    return _write(password, '');
  }

  /// Turns automatic backups on with this password, or off when it is null.
  static Future<void> setAutomatic(String? password) async {
    Session.require(Permission.manageUsers);
    if (password == null) {
      await _storage.delete(key: _passwordKey);
    } else {
      _checkPassword(password);
      await _storage.write(key: _passwordKey, value: password);
    }
    await AuditLog.write(
      await AppDatabase.main,
      password == null ? 'إيقاف النسخ التلقائي' : 'تشغيل النسخ التلقائي',
    );
  }

  static Future<bool> isAutomatic() async =>
      await _storage.read(key: _passwordKey) != null;

  /// Runs after sign-in and on closing. It only copies the data, so it needs no
  /// permission. A failure is logged and never blocks the user.
  static Future<void> runAutomatic() async {
    if (_running) return;
    _running = true;
    try {
      final password = await _storage.read(key: _passwordKey);
      if (password == null) return;

      await _write(password, _autoPrefix);

      final automatic = (await _files())
          .where((file) => file.uri.pathSegments.last.startsWith(_autoPrefix))
          .toList();
      for (final old in automatic.skip(_keptAutoBackups)) {
        await _delete(old);
      }
    } catch (error) {
      await AuditLog.write(
        await AppDatabase.main,
        'فشل النسخ التلقائي',
        '$error',
      );
    } finally {
      _running = false;
    }
  }

  static Future<List<File>> _files() async {
    final files = (await _folder())
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.eyadbackup'))
        .toList();
    files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    return files;
  }

  static const _extension = '.eyadbackup';

  /// The file of [site] that belongs to the backup at [backup].
  static String _siteBackup(String backup, int site) =>
      '${_withoutExtension(backup)}-site$site.eyadsite';

  static String _withoutExtension(String backup) =>
      backup.substring(0, backup.length - _extension.length);

  static Future<void> _delete(File backup) async {
    final siteFiles = '${_withoutExtension(backup.path)}-site';
    for (final file in backup.parent.listSync().whereType<File>()) {
      if (file.path.startsWith(siteFiles)) await file.delete();
    }
    await backup.delete();
  }

  /// The sites besides the first one that the database [db] lists.
  static Future<List<int>> _otherSites(DatabaseExecutor db) async {
    final table = await db.query('sqlite_master', where: "name = 'sites'");
    if (table.isEmpty) return [];

    final rows = await db.query(
      'sites',
      where: 'id != ?',
      whereArgs: [AppDatabase.firstSite],
      orderBy: 'id',
    );
    return [for (final row in rows) row['id'] as int];
  }

  static void _checkPassword(String password) {
    if (password.length < AuthService.minPasswordLength) {
      throw const AuthError('كلمة مرور النسخة لازم 8 على الأقل');
    }
  }

  static Future<String> _write(String password, String prefix) async {
    final stamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final separator = Platform.pathSeparator;
    final target =
        '${(await _folder()).path}$separator$prefix$stamp$_extension';

    final db = await AppDatabase.main;
    // The first site last, so a listed backup already has all its sites.
    for (final site in await _otherSites(db)) {
      await _copy(
        await AppDatabase.of(site),
        _siteBackup(target, site),
        password,
      );
    }
    await _copy(db, target, password);

    await AuditLog.write(db, 'نسخة احتياطية');
    return target;
  }

  static Future<void> _copy(Database db, String to, String password) async {
    await db.execute('VACUUM INTO ?', [to]);
    await _rekey(
      to,
      from: _deviceKey(await AppDatabase.key()),
      to: _passphrase(password),
    );
  }

  /// Replaces all current data with the backup, then signs out.
  static Future<void> restore(File backup, String password) async {
    Session.require(Permission.manageUsers);

    final path = await AppDatabase.path();
    // Every file is prepared before any current one is touched.
    final staged = <String, File>{};
    try {
      staged[path] = await _stage(backup, path, password);
      for (final site in await _sitesIn(staged[path]!.path)) {
        final file = File(_siteBackup(backup.path, site));
        if (!await file.exists()) {
          throw const AuthError('ملف موقع ناقص من النسخة');
        }
        final target = await AppDatabase.path(site);
        staged[target] = await _stage(file, target, password);
      }
    } catch (error) {
      for (final file in staged.values) {
        await file.delete();
      }
      rethrow;
    }

    await AppDatabase.close();
    await File(path).copy('$path.before-restore');
    for (final old in await AppDatabase.siteFiles()) {
      await old.rename('${old.path}.before-restore');
    }
    for (final MapEntry(key: target, value: file) in staged.entries) {
      await file.rename(target);
    }
    SiteService.reset();
    AuthService.signOut();
  }

  /// A copy of [backup] beside [target], readable with this computer's key.
  static Future<File> _stage(
    File backup,
    String target,
    String password,
  ) async {
    final staged = await backup.copy('$target.restore');
    try {
      await _rekey(
        staged.path,
        from: _passphrase(password),
        to: _deviceKey(await AppDatabase.key()),
      );
    } on DatabaseException {
      await staged.delete();
      throw const AuthError('كلمة المرور غلط أو الملف تالف');
    }
    return staged;
  }

  static Future<List<int>> _sitesIn(String path) async {
    final key = _deviceKey(await AppDatabase.key());
    final db = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        singleInstance: false,
        onConfigure: (db) => db.execute('PRAGMA key = $key'),
      ),
    );
    try {
      return await _otherSites(db);
    } finally {
      await db.close();
    }
  }

  static String _deviceKey(String hex) => '"x\'$hex\'"';

  static String _passphrase(String password) =>
      "'${password.replaceAll("'", "''")}'";

  /// Re-encrypts the database file at [path]; fails if [from] is wrong.
  static Future<void> _rekey(
    String path, {
    required String from,
    required String to,
  }) async {
    final db = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        singleInstance: false,
        onConfigure: (db) => db.execute('PRAGMA key = $from'),
      ),
    );

    try {
      await db.query('users', limit: 1);
      await db.execute('PRAGMA rekey = $to');
    } finally {
      await db.close();
    }
  }
}

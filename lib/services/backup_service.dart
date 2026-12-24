import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../security/permissions.dart';
import 'audit_log.dart';
import 'auth_service.dart';
import 'database.dart';

/// Backups are encrypted with a password chosen by the manager, so they can be
/// restored on another computer.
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
      await AppDatabase.instance,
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
        await old.delete();
      }
    } catch (error) {
      await AuditLog.write(
        await AppDatabase.instance,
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

  static void _checkPassword(String password) {
    if (password.length < AuthService.minPasswordLength) {
      throw const AuthError('كلمة مرور النسخة لازم 8 على الأقل');
    }
  }

  static Future<String> _write(String password, String prefix) async {
    final stamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final separator = Platform.pathSeparator;
    final target =
        '${(await _folder()).path}$separator$prefix$stamp.eyadbackup';

    final db = await AppDatabase.instance;
    await db.execute('VACUUM INTO ?', [target]);
    await _rekey(
      target,
      from: _deviceKey(await AppDatabase.key()),
      to: _passphrase(password),
    );

    await AuditLog.write(db, 'نسخة احتياطية');
    return target;
  }

  /// Replaces all current data with the backup, then signs out.
  static Future<void> restore(File backup, String password) async {
    Session.require(Permission.manageUsers);

    final path = await AppDatabase.path();
    final staged = await backup.copy('$path.restore');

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

    await AppDatabase.close();
    await File(path).copy('$path.before-restore');
    await staged.rename(path);
    AuthService.signOut();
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

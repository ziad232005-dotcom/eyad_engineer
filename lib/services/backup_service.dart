import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../security/permissions.dart';
import 'audit_log.dart';
import 'auth_service.dart';
import 'database.dart';

/// Backups are encrypted with a password chosen by the manager, so they can be
/// restored on another computer.
class BackupService {
  static Future<Directory> _folder() async {
    final documents = await getApplicationDocumentsDirectory();
    return Directory('${documents.path}${Platform.pathSeparator}EyadBackups')
        .create(recursive: true);
  }

  static Future<List<File>> backups() async {
    Session.require(Permission.manageUsers);

    final files = (await _folder())
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.eyadbackup'))
        .toList();
    files.sort((a, b) => b.path.compareTo(a.path));
    return files;
  }

  static Future<String> create(String password) async {
    Session.require(Permission.manageUsers);
    if (password.length < AuthService.minPasswordLength) {
      throw const AuthError('كلمة مرور النسخة لازم 8 على الأقل');
    }

    final stamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final target =
        '${(await _folder()).path}${Platform.pathSeparator}$stamp.eyadbackup';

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

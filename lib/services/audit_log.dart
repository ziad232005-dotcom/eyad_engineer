import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../security/permissions.dart';
import 'database.dart';

class AuditLog {
  static Future<void> write(
    DatabaseExecutor db,
    String action, [
    String details = '',
  ]) async {
    await db.insert('audit_log', {
      'username': Session.current?.username ?? '-',
      'action': action,
      'details': details,
    });
  }

  /// The log of the current site, together with sign-ins and user changes.
  static Future<List<Map<String, Object?>>> latest() async {
    Session.require(Permission.manageUsers);

    final log = await _latestOf(await AppDatabase.instance);
    if (AppDatabase.site == AppDatabase.firstSite) return log;

    return [...log, ...await _latestOf(await AppDatabase.main)]
      ..sort((a, b) => '${b['at']}'.compareTo('${a['at']}'));
  }

  static Future<List<Map<String, Object?>>> _latestOf(DatabaseExecutor db) =>
      db.query('audit_log', orderBy: 'id DESC', limit: 500);
}

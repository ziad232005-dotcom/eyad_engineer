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

  static Future<List<Map<String, Object?>>> latest() async {
    Session.require(Permission.manageUsers);

    final db = await AppDatabase.instance;
    return db.query('audit_log', orderBy: 'id DESC', limit: 500);
  }
}

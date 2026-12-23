import '../security/password_hasher.dart';
import '../security/permissions.dart';
import 'audit_log.dart';
import 'database.dart';

/// Thrown with a message that can be shown to the user.
class AuthError implements Exception {
  const AuthError(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthService {
  static const minPasswordLength = 8;
  static const _maxAttempts = 5;
  static const _lockDuration = Duration(minutes: 5);
  static const _wrongCredentials = AuthError('اسم المستخدم أو كلمة المرور غلط');

  static Future<bool> hasUsers() async {
    final db = await AppDatabase.instance;
    return (await db.query('users', limit: 1)).isNotEmpty;
  }

  /// Creates the manager account on first run, when there are no users yet.
  static Future<void> createFirstManager(
    String username,
    String password,
  ) async {
    if (await hasUsers()) throw const PermissionDenied();
    await _insertUser(username, password, Role.manager);
  }

  static Future<void> signIn(String username, String password) async {
    final db = await AppDatabase.instance;
    final rows = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username.trim()],
    );
    if (rows.isEmpty) throw _wrongCredentials;

    final user = rows.first;
    final id = user['id'] as int;
    final lockedUntil = DateTime.tryParse(
      (user['locked_until'] as String?) ?? '',
    );

    if (lockedUntil != null && lockedUntil.isAfter(DateTime.now())) {
      throw const AuthError('الحساب مقفول مؤقتا، جرب بعد 5 دقائق');
    }

    final hash = user['password_hash'] as String;
    if (!await PasswordHasher.verify(password, hash)) {
      final attempts = (user['failed_attempts'] as int) + 1;
      final lock = attempts >= _maxAttempts;

      await db.update(
        'users',
        {
          'failed_attempts': lock ? 0 : attempts,
          'locked_until': lock
              ? DateTime.now().add(_lockDuration).toIso8601String()
              : null,
        },
        where: 'id = ?',
        whereArgs: [id],
      );
      await AuditLog.write(db, 'محاولة دخول فاشلة', user['username'] as String);
      throw _wrongCredentials;
    }

    await db.update(
      'users',
      {'failed_attempts': 0, 'locked_until': null},
      where: 'id = ?',
      whereArgs: [id],
    );
    Session.current = AppUser(
      id: id,
      username: user['username'] as String,
      role: Role.values.byName(user['role'] as String),
    );
    await AuditLog.write(db, 'تسجيل دخول');
  }

  static void signOut() => Session.current = null;

  static Future<List<AppUser>> users() async {
    Session.require(Permission.manageUsers);

    final db = await AppDatabase.instance;
    final rows = await db.query('users', orderBy: 'id');
    return [
      for (final row in rows)
        AppUser(
          id: row['id'] as int,
          username: row['username'] as String,
          role: Role.values.byName(row['role'] as String),
        ),
    ];
  }

  static Future<void> addUser(
    String username,
    String password,
    Role role,
  ) async {
    Session.require(Permission.manageUsers);
    await _insertUser(username, password, role);
  }

  static Future<void> deleteUser(AppUser user) async {
    final current = Session.require(Permission.manageUsers);
    // This also guarantees that at least one manager always remains.
    if (user.id == current.id) {
      throw const AuthError('مينفعش تحذف حسابك');
    }

    final db = await AppDatabase.instance;
    await db.delete('users', where: 'id = ?', whereArgs: [user.id]);
    await AuditLog.write(db, 'حذف مستخدم', user.username);
  }

  /// Requires the current password, so an unattended session cannot be taken over.
  static Future<void> changeOwnPassword(
    String currentPassword,
    String newPassword,
  ) async {
    final user = Session.current;
    if (user == null) throw const PermissionDenied();

    final db = await AppDatabase.instance;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [user.id]);
    final hash = rows.first['password_hash'] as String;
    if (!await PasswordHasher.verify(currentPassword, hash)) {
      throw const AuthError('كلمة المرور الحالية غلط');
    }

    await _savePassword(user.id, newPassword);
  }

  /// Lets a manager reset another user's password.
  static Future<void> resetPassword(int userId, String password) async {
    Session.require(Permission.manageUsers);
    await _savePassword(userId, password);
  }

  static Future<void> _savePassword(int userId, String password) async {
    _checkPassword(password);

    final db = await AppDatabase.instance;
    await db.update(
      'users',
      {
        'password_hash': await PasswordHasher.hash(password),
        'failed_attempts': 0,
        'locked_until': null,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
    await AuditLog.write(db, 'تغيير كلمة مرور', '#$userId');
  }

  static void _checkPassword(String password) {
    if (password.length < minPasswordLength) {
      throw const AuthError('كلمة المرور لازم 8 حروف أو أرقام على الأقل');
    }
  }

  static Future<void> _insertUser(
    String username,
    String password,
    Role role,
  ) async {
    final name = username.trim();
    if (name.isEmpty) throw const AuthError('اكتب اسم المستخدم');
    _checkPassword(password);

    final db = await AppDatabase.instance;
    final existing = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [name],
    );
    if (existing.isNotEmpty) throw const AuthError('الاسم ده موجود بالفعل');

    await db.insert('users', {
      'username': name,
      'password_hash': await PasswordHasher.hash(password),
      'role': role.name,
    });
    await AuditLog.write(db, 'إضافة مستخدم', '$name (${role.label})');
  }
}

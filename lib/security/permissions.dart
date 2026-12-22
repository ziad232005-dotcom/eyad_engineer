/// What a signed-in user may do.
enum Permission {
  recordWork,
  viewCompanies,
  viewFinance,
  recordPayments,
  editRecords,
  manageLists,
  deleteRecords,
  manageUsers,
}

enum Role {
  manager('مدير'),
  accountant('محاسب'),
  supervisor('مشرف');

  const Role(this.label);

  final String label;

  bool can(Permission permission) => switch (this) {
        Role.manager => true,
        Role.accountant => permission != Permission.deleteRecords &&
            permission != Permission.manageUsers,
        Role.supervisor => permission == Permission.recordWork,
      };
}

class PermissionDenied implements Exception {
  const PermissionDenied();

  @override
  String toString() => 'ليس لديك صلاحية لهذه العملية';
}

class AppUser {
  const AppUser({required this.id, required this.username, required this.role});

  final int id;
  final String username;
  final Role role;
}

/// The signed-in user for the running app.
class Session {
  static AppUser? current;

  static bool can(Permission permission) =>
      current?.role.can(permission) ?? false;

  static AppUser require(Permission permission) {
    final user = current;
    if (user == null || !user.role.can(permission)) {
      throw const PermissionDenied();
    }
    return user;
  }
}

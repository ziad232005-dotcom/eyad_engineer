import 'dart:io';

import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../../services/audit_log.dart';
import '../../services/auth_service.dart';
import '../../services/backup_service.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/records_table.dart';
import '../auth/login_page.dart';
import 'import_action.dart';

/// Users, backups and the activity log. Managers only.
class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  List<AppUser> _users = [];
  List<Map<String, Object?>> _log = [];
  bool _automatic = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => guard(context, () async {
    final users = await AuthService.users();
    final log = await AuditLog.latest();
    final automatic = await BackupService.isAutomatic();
    if (mounted) {
      setState(() {
        _users = users;
        _log = log;
        _automatic = automatic;
      });
    }
  });

  Future<void> _addUser(Role role) async {
    final values = await showFormPage(
      context,
      title: 'إضافة ${role.label}',
      fields: const [
        FormFieldSpec('اسم المستخدم'),
        FormFieldSpec('كلمة المرور', obscure: true),
      ],
    );
    if (values == null || !mounted) return;

    await guard(context, () async {
      await AuthService.addUser(values[0], values[1], role);
      await _load();
    });
  }

  Future<void> _resetPassword(AppUser user) async {
    final values = await showFormPage(
      context,
      title: 'كلمة مرور جديدة: ${user.username}',
      fields: const [FormFieldSpec('كلمة المرور', obscure: true)],
    );
    if (values == null || !mounted) return;

    await guard(context, () async {
      await AuthService.resetPassword(user.id, values.first);
      await _load();
    });
  }

  Future<void> _deleteUser(AppUser user) async {
    if (!await confirmDelete(context) || !mounted) return;

    await guard(context, () async {
      await AuthService.deleteUser(user);
      await _load();
    });
  }

  Future<void> _backup() async {
    final values = await showFormPage(
      context,
      title: 'نسخة احتياطية',
      fields: const [FormFieldSpec('كلمة مرور للنسخة', obscure: true)],
    );
    if (values == null || !mounted) return;

    await guard(context, () async {
      final path = await BackupService.create(values.first);
      if (mounted) showMessage(context, 'اتحفظت في $path');
      await _load();
    });
  }

  Future<void> _setAutomatic(bool enabled) async {
    String? password;
    if (enabled) {
      final values = await showFormPage(
        context,
        title: 'النسخ التلقائي',
        fields: const [FormFieldSpec('كلمة مرور للنسخ', obscure: true)],
      );
      if (values == null || !mounted) return;
      password = values.first;
    }

    await guard(context, () async {
      await BackupService.setAutomatic(password);
      await BackupService.runAutomatic();
      await _load();
    });
  }

  /// Restores a chosen backup file, replacing the current data.
  Future<void> _restore() => guard(context, () async {
    final backups = await BackupService.backups();
    if (!mounted) return;
    if (backups.isEmpty) {
      showMessage(context, 'مفيش نسخ في فولدر EyadBackups');
      return;
    }

    final values = await showFormPage(
      context,
      title: 'استرجاع نسخة (هتستبدل البيانات الحالية)',
      fields: [
        FormFieldSpec.choice(
          'النسخة',
          choices: {
            for (final file in backups) file.path: file.uri.pathSegments.last,
          },
          initial: backups.first.path,
        ),
        const FormFieldSpec('كلمة مرور النسخة', obscure: true),
      ],
    );
    if (values == null || !mounted) return;

    // The root navigator, so the sidebar closes as well. Taken before the
    // restore, which reopens the first site and so replaces this page.
    final navigator = Navigator.of(context, rootNavigator: true);
    await BackupService.restore(File(values[0]), values[1]);
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  });

  Widget _usersTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final role in Role.values)
              ElevatedButton(
                onPressed: () => _addUser(role),
                child: Text('إضافة ${role.label}'),
              ),
          ],
        ),
        for (final user in _users)
          Card(
            child: ListTile(
              title: Text(user.username),
              subtitle: Text(user.role.label),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (user.id != Session.current?.id) ...[
                    IconButton(
                      icon: const Icon(Icons.password),
                      onPressed: () => _resetPassword(user),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteUser(user),
                    ),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 20),
        SwitchListTile(
          title: const Text('نسخة احتياطية تلقائية'),
          subtitle: const Text(
            'بعد تسجيل الدخول وعند الخروج والقفل، وبيفضل آخر 10 نسخ',
          ),
          value: _automatic,
          onChanged: _setAutomatic,
        ),
        OutlinedButton(
          onPressed: _backup,
          child: const Text('عمل نسخة احتياطية'),
        ),
        OutlinedButton(onPressed: _restore, child: const Text('استرجاع نسخة')),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          icon: const Icon(Icons.upload_file),
          label: const Text('استيراد بيانات من ملف'),
          onPressed: () async {
            await importFromFile(context);
            if (mounted) await _load();
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الإدارة'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'المستخدمين'),
              Tab(text: 'سجل العمليات'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _usersTab(),
            RecordsTable(
              columns: const {
                'at': 'الوقت',
                'username': 'المستخدم',
                'action': 'العملية',
                'details': 'التفاصيل',
              },
              rows: _log,
            ),
          ],
        ),
      ),
    );
  }
}

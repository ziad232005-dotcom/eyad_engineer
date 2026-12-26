import 'dart:io';

import 'package:flutter/foundation.dart';

import '../security/permissions.dart';
import 'audit_log.dart';
import 'data_service.dart';
import 'database.dart';

/// A work site with books of its own.
class Site {
  const Site(this.id, this.name);

  final int id;
  final String name;
}

/// The list of sites and which one is open.
class SiteService {
  static final sites = ValueNotifier<List<Site>>([]);
  static final current = ValueNotifier<int>(AppDatabase.firstSite);

  static String get currentName => sites.value
      .where((site) => site.id == current.value)
      .map((site) => site.name)
      .join();

  static Future<void> load() async {
    final db = await AppDatabase.main;
    sites.value = [
      for (final row in await db.query('sites', orderBy: 'id'))
        Site(row['id'] as int, row['name'] as String),
    ];
  }

  static void open(int id) {
    AppDatabase.useSite(id);
    current.value = id;
  }

  /// Back to the first site, after the data was replaced.
  static void reset() => open(AppDatabase.firstSite);

  static Future<void> add(String name) async {
    Session.require(Permission.manageLists);
    await _requireFreeName(name);

    final db = await AppDatabase.main;
    final id = await db.insert('sites', {'name': name});
    // A restore can leave the file of a site that is no longer listed.
    final leftover = File(await AppDatabase.path(id));
    if (await leftover.exists()) {
      await leftover.rename('${leftover.path}.old');
    }
    await AppDatabase.of(id);
    await AuditLog.write(db, 'إضافة موقع', name);
    await load();
  }

  static Future<void> rename(int id, String name) async {
    Session.require(Permission.editRecords);
    await _requireFreeName(name);

    final db = await AppDatabase.main;
    await db.update('sites', {'name': name}, where: 'id = ?', whereArgs: [id]);
    await AuditLog.write(db, 'تعديل موقع', '#$id $name');
    await load();
  }

  static Future<void> _requireFreeName(String name) async {
    final db = await AppDatabase.main;
    final taken = await db.query('sites', where: 'name = ?', whereArgs: [name]);
    if (taken.isNotEmpty) throw const DataError('الموقع ده موجود بالفعل');
  }
}

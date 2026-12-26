import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../security/password_hasher.dart';
import 'local_database.dart';

/// The database files of the app. Every site keeps its records in its own
/// file. The first site's file also holds the users and the list of sites.
class AppDatabase {
  static const fileName = 'eyad_engineer.secure.db';
  static const firstSite = 1;
  static const _keyName = 'database_key';

  static final _open = <int, Future<Database>>{};
  static int _site = firstSite;

  /// The site whose records the screens show.
  static int get site => _site;
  static void useSite(int id) => _site = id;

  /// The records of the current site.
  static Future<Database> get instance => of(_site);

  /// Users and the list of sites.
  static Future<Database> get main => of(firstSite);

  static Future<Database> of(int site) => _open[site] ??= _openSite(site);

  static Future<String> path([int site = firstSite]) async {
    final directory = await getApplicationSupportDirectory();
    final name = site == firstSite ? fileName : 'eyad_site_$site.secure.db';
    return '${directory.path}${Platform.pathSeparator}$name';
  }

  /// The files of the sites besides the first one.
  static Future<List<File>> siteFiles() async {
    final directory = await getApplicationSupportDirectory();
    final pattern = RegExp(r'^eyad_site_\d+\.secure\.db$');
    return directory
        .listSync()
        .whereType<File>()
        .where((file) => pattern.hasMatch(file.uri.pathSegments.last))
        .toList();
  }

  /// The key is kept by the operating system's protected storage.
  static Future<String> key() async {
    const storage = FlutterSecureStorage();

    final existing = await storage.read(key: _keyName);
    if (existing != null) return existing;

    // A new key could never open an existing file.
    if (await File(await path()).exists()) {
      throw StateError('The database key is missing');
    }

    final created = PasswordHasher.randomBytes(32)
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    await storage.write(key: _keyName, value: created);
    return created;
  }

  static Future<void> close() async {
    final open = _open.values.toList();
    _open.clear();
    _site = firstSite;
    for (final db in open) {
      await (await db).close();
    }
  }

  static Future<Database> _openSite(int site) async =>
      LocalDatabase.open(await path(site), hexKey: await key());
}

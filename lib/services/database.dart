import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../security/password_hasher.dart';
import 'local_database.dart';

/// The single shared database connection of the app.
class AppDatabase {
  static const fileName = 'eyad_engineer.secure.db';
  static const _keyName = 'database_key';

  static Future<Database>? _instance;

  static Future<Database> get instance => _instance ??= _open();

  static Future<String> path() async {
    final directory = await getApplicationSupportDirectory();
    return '${directory.path}${Platform.pathSeparator}$fileName';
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
    final open = _instance;
    _instance = null;
    await (await open)?.close();
  }

  static Future<Database> _open() async =>
      LocalDatabase.open(await path(), hexKey: await key());
}

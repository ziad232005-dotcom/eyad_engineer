import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// Prepares a statement for sending through WhatsApp on Windows.
///
/// WhatsApp does not let other apps attach files, so the PDF is put on the
/// clipboard and the user pastes it into the opened chat.
class WhatsAppService {
  static Future<void> send({
    required String number,
    required String message,
    required String fileName,
    required Uint8List pdf,
  }) async {
    final file = await _save(fileName, pdf);
    await _copyFileToClipboard(file);
    await _openChat(number, message);
  }

  static Future<File> _save(String fileName, Uint8List bytes) async {
    final documents = await getApplicationDocumentsDirectory();
    final folder = await Directory(
      '${documents.path}${Platform.pathSeparator}EyadStatements',
    ).create(recursive: true);

    // Removes characters Windows does not allow in file names.
    final safe = fileName.replaceAll(RegExp(r'[<>:"/\\|?*]'), '-');
    final file = File('${folder.path}${Platform.pathSeparator}$safe.pdf');
    return file.writeAsBytes(bytes);
  }

  static Future<void> _copyFileToClipboard(File file) async {
    // The path travels in an environment variable, never inside the command,
    // so a name cannot be run as PowerShell code.
    final result = await Process.run(
      'powershell',
      [
        '-NoProfile',
        '-Command',
        r'Set-Clipboard -LiteralPath $env:EYAD_STATEMENT',
      ],
      environment: {'EYAD_STATEMENT': file.path},
    );
    if (result.exitCode != 0) {
      throw FileSystemException('تعذر نسخ الملف، هتلاقيه في', file.path);
    }
  }

  static Future<void> _openChat(String number, String message) async {
    final url = Uri.https('wa.me', '/$number', {'text': message});
    await Process.run('rundll32', ['url.dll,FileProtocolHandler', '$url']);
  }
}

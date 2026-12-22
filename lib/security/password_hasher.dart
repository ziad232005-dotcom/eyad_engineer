import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Salted PBKDF2-HMAC-SHA256 password hashing.
/// Stored format: `iterations:salt:hash` (salt and hash in base64).
class PasswordHasher {
  static const _iterations = 150000;
  static const _saltLength = 16;

  static Uint8List randomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List.generate(length, (_) => random.nextInt(256)),
    );
  }

  static Future<String> hash(String password) {
    final salt = randomBytes(_saltLength);

    // Runs off the UI thread because hashing is deliberately slow.
    return Isolate.run(() {
      final derived = _derive(password, salt, _iterations);
      return '$_iterations:${base64Encode(salt)}:${base64Encode(derived)}';
    });
  }

  static Future<bool> verify(String password, String stored) {
    return Isolate.run(() {
      final parts = stored.split(':');
      if (parts.length != 3) return false;

      final iterations = int.parse(parts[0]);
      final expected = base64Decode(parts[2]);
      final actual = _derive(password, base64Decode(parts[1]), iterations);

      return _constantTimeEquals(actual, expected);
    });
  }

  /// A single PBKDF2 block, which is exactly the SHA-256 output length.
  static List<int> _derive(String password, List<int> salt, int iterations) {
    final hmac = Hmac(sha256, utf8.encode(password));

    var block = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
    final result = Uint8List.fromList(block);

    for (var i = 1; i < iterations; i++) {
      block = hmac.convert(block).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= block[j];
      }
    }

    return result;
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;

    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }
    return difference == 0;
  }
}

// Optional password for "Save a copy" (owner decision L4, 11 Nov 2026).
//
// A protected copy is the ordinary backup text (format 1, see backup.dart)
// encrypted with AES-256-GCM. The key comes from the user's password via
// Argon2id (19 MiB memory, 2 passes, OWASP's minimum), with a random salt
// stored in the file. Nothing about the password is stored, so a forgotten
// password cannot be recovered by anyone, including GarbhMitra. The work
// runs in a background isolate so the screen does not freeze.
//
// File shape (format 2): {"app":"GarbhMitra","format":2,"protected":true,
//   "kdf":{"name":"argon2id","memoryKiB":..,"iterations":..,
//          "parallelism":..,"salt":"<base64>"},
//   "cipher":"aes-256-gcm","data":"<base64 nonce+ciphertext+tag>"}
// Older app versions see format 2 and say "made by a newer version",
// without changing anything.

import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import 'backup.dart';

/// The password could not open the copy (wrong password, or the file was
/// changed).
class WrongPasswordException implements Exception {
  const WrongPasswordException();
}

/// Locks and unlocks backup text with a password. Replaced in widget tests.
class BackupLock {
  const BackupLock();

  static const int protectedFormat = 2;
  static const int minPasswordLength = 8;

  // Argon2id settings for new copies. Old copies keep the settings
  // written in their own file.
  static const int _memoryKiB = 19456;
  static const int _iterations = 2;
  static const int _parallelism = 1;
  static final List<int> _aad = utf8.encode('GarbhMitra-backup-v2');

  /// True if [text] is a password-protected GarbhMitra copy.
  static bool isProtected(String text) {
    try {
      final d = jsonDecode(text);
      return d is Map &&
          d['app'] == Backup.appName &&
          d['format'] == protectedFormat &&
          d['protected'] == true;
    } catch (_) {
      return false;
    }
  }

  /// Encrypts the backup text [plain] with [password].
  Future<String> protect(String plain, String password) =>
      Isolate.run(() => protectNow(plain, password));

  /// Decrypts a protected copy. Throws [WrongPasswordException] if the
  /// password is wrong, or [FormatException] if the file is damaged.
  Future<String> unprotect(String text, String password) =>
      Isolate.run(() => unprotectNow(text, password));

  /// Same as [protect], on the current isolate (also used by tests).
  static Future<String> protectNow(String plain, String password) async {
    final rng = Random.secure();
    final salt = List<int>.generate(16, (_) => rng.nextInt(256));
    final key = await _deriveKey(
      password,
      salt,
      memoryKiB: _memoryKiB,
      iterations: _iterations,
      parallelism: _parallelism,
    );
    final box = await AesGcm.with256bits().encrypt(
      utf8.encode(plain),
      secretKey: key,
      aad: _aad,
    );
    return const JsonEncoder.withIndent(' ').convert({
      'app': Backup.appName,
      'format': protectedFormat,
      'protected': true,
      'kdf': {
        'name': 'argon2id',
        'memoryKiB': _memoryKiB,
        'iterations': _iterations,
        'parallelism': _parallelism,
        'salt': base64Encode(salt),
      },
      'cipher': 'aes-256-gcm',
      'data': base64Encode(box.concatenation()),
    });
  }

  /// Same as [unprotect], on the current isolate (also used by tests).
  static Future<String> unprotectNow(String text, String password) async {
    final Map d;
    final List<int> salt;
    final int memoryKiB, iterations, parallelism;
    final SecretBox box;
    final aes = AesGcm.with256bits();
    try {
      d = jsonDecode(text) as Map;
      final kdf = d['kdf'] as Map;
      if (kdf['name'] != 'argon2id' || d['cipher'] != 'aes-256-gcm') {
        throw const FormatException('unknown method');
      }
      salt = base64Decode(kdf['salt'] as String);
      memoryKiB = kdf['memoryKiB'] as int;
      iterations = kdf['iterations'] as int;
      parallelism = kdf['parallelism'] as int;
      // Refuse absurd settings instead of freezing the phone.
      if (memoryKiB < 8 ||
          memoryKiB > 262144 ||
          iterations < 1 ||
          iterations > 10 ||
          parallelism < 1 ||
          parallelism > 4) {
        throw const FormatException('bad settings');
      }
      box = SecretBox.fromConcatenation(
        base64Decode(d['data'] as String),
        nonceLength: aes.nonceLength,
        macLength: aes.macAlgorithm.macLength,
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('damaged');
    }
    final key = await _deriveKey(
      password,
      salt,
      memoryKiB: memoryKiB,
      iterations: iterations,
      parallelism: parallelism,
    );
    try {
      final clear = await aes.decrypt(box, secretKey: key, aad: _aad);
      return utf8.decode(clear);
    } on SecretBoxAuthenticationError {
      throw const WrongPasswordException();
    }
  }

  static Future<SecretKey> _deriveKey(
    String password,
    List<int> salt, {
    required int memoryKiB,
    required int iterations,
    required int parallelism,
  }) => Argon2id(
    memory: memoryKiB,
    iterations: iterations,
    parallelism: parallelism,
    hashLength: 32,
  ).deriveKeyFromPassword(password: password, nonce: salt);
}

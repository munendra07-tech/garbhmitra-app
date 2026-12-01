// Encrypts everything the app saves on the phone (owner decision L2,
// 11 Nov 2026).
//
// How it works: every feature still saves through SharedPreferences, as
// before. This file puts a layer under SharedPreferences that encrypts each
// value with AES-256-GCM before it reaches the phone's storage, and decrypts
// it when the app reads it. The 256-bit key is random, made on the phone,
// and kept by Android's secure key store (flutter_secure_storage); it never
// leaves the phone and is never backed up. Android Auto Backup is switched
// off (AndroidManifest.xml), so the encrypted data is never restored
// somewhere without its key.
//
// Safety rules:
// - Older, unencrypted values are encrypted once, silently, at start-up.
// - A new key is NEVER made while encrypted values exist: that would make
//   them unreadable for good. If the key cannot be read, the app keeps
//   working and the encrypted sections show the usual "could not be read"
//   message instead of looking empty.
// - If the secure key store fails, the app keeps working without
//   encryption rather than losing data.
// - Save a copy still writes the readable file the user chose to make.

import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

/// Where the encryption key is kept. Replaceable in tests.
abstract class LocalKeyStore {
  Future<List<int>?> read();
  Future<void> write(List<int> key);
}

/// The real key store: Android's secure key store via flutter_secure_storage.
class SecureKeyStore implements LocalKeyStore {
  const SecureKeyStore();

  static const String _name = 'garbhmitra_local_key_v1';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  @override
  Future<List<int>?> read() async {
    final s = await _storage.read(key: _name);
    return s == null ? null : base64Decode(s);
  }

  @override
  Future<void> write(List<int> key) =>
      _storage.write(key: _name, value: base64Encode(key));
}

class LocalEncryption {
  static EncryptedPreferencesStore? _store;

  /// True when saved data is being encrypted.
  static bool get active => _store?.hasKey ?? false;

  /// Storage keys (with the 'flutter.' prefix) whose value could not be
  /// opened on this phone.
  static Set<String> get unreadableKeys =>
      Set.unmodifiable(_store?.unreadableKeys ?? const <String>{});

  /// Call once at start-up, before anything reads SharedPreferences.
  /// Never throws: on any problem the app keeps working.
  static Future<void> install({
    LocalKeyStore keyStore = const SecureKeyStore(),
  }) async {
    final current = SharedPreferencesStorePlatform.instance;
    if (current is EncryptedPreferencesStore) return;

    var hasEncrypted = false;
    try {
      final raw = await current.getAll();
      hasEncrypted = raw.values.any(EncryptedPreferencesStore.isEncrypted);
    } catch (_) {}

    SecretKey? key;
    try {
      key = await _loadOrCreateKey(keyStore, mayCreate: !hasEncrypted);
    } catch (_) {
      key = null;
    }

    final store = EncryptedPreferencesStore(current, key);
    SharedPreferencesStorePlatform.instance = store;
    _store = store;
    try {
      await store.encryptPlainValues();
    } catch (_) {}
  }

  static Future<SecretKey?> _loadOrCreateKey(
    LocalKeyStore keyStore, {
    required bool mayCreate,
  }) async {
    final saved = await keyStore.read();
    if (saved != null && saved.length == 32) return SecretKey(saved);
    // Never replace a key while data encrypted with it may exist.
    if (!mayCreate) return null;
    final rng = Random.secure();
    final fresh = List<int>.generate(32, (_) => rng.nextInt(256));
    await keyStore.write(fresh);
    // Only use the key once it is certainly saved; otherwise data written
    // with it could not be read after a restart.
    final check = await keyStore.read();
    if (check == null || !listEquals(check, fresh)) {
      throw StateError('key not saved');
    }
    return SecretKey(fresh);
  }

  /// Puts the plain store back (tests only).
  @visibleForTesting
  static void debugReset() {
    final s = _store;
    if (s != null && SharedPreferencesStorePlatform.instance == s) {
      SharedPreferencesStorePlatform.instance = s.inner;
    }
    _store = null;
  }
}

/// SharedPreferences storage that encrypts every value. Values are stored
/// as text: `gmenc1:<type>:<base64 of nonce + ciphertext + tag>`. The
/// storage key is bound to the value (as additional data), so a value
/// copied to another key does not open.
class EncryptedPreferencesStore extends SharedPreferencesStorePlatform {
  EncryptedPreferencesStore(this.inner, this._key);

  final SharedPreferencesStorePlatform inner;
  final SecretKey? _key;
  final Set<String> unreadableKeys = {};

  static final AesGcm _aes = AesGcm.with256bits();
  static const String _tag = 'gmenc1';

  /// What a text value that cannot be opened reads as. No feature can
  /// read it, so that section shows its usual "could not be read" message
  /// (and locks editing) instead of looking empty.
  static const String unreadableMarker = 'gm-unreadable';

  bool get hasKey => _key != null;

  static bool isEncrypted(Object? v) => v is String && v.startsWith('$_tag:');

  static String? _typeOf(Object v) => switch (v) {
    String() => 'String',
    bool() => 'Bool',
    int() => 'Int',
    double() => 'Double',
    List() => 'StringList',
    _ => null,
  };

  Future<String> _seal(String valueType, String key, Object value) async {
    final box = await _aes.encrypt(
      utf8.encode(jsonEncode(value)),
      secretKey: _key!,
      aad: utf8.encode(key),
    );
    return '$_tag:$valueType:${base64Encode(box.concatenation())}';
  }

  Future<Object?> _open(String key, String stored) async {
    final parts = stored.split(':');
    final type = parts.length == 3 ? parts[1] : null;
    if (type == null || _key == null) return _unreadable(key, type);
    try {
      final box = SecretBox.fromConcatenation(
        base64Decode(parts[2]),
        nonceLength: _aes.nonceLength,
        macLength: _aes.macAlgorithm.macLength,
      );
      final clear = await _aes.decrypt(
        box,
        secretKey: _key,
        aad: utf8.encode(key),
      );
      final value = jsonDecode(utf8.decode(clear));
      return switch (type) {
        'StringList' => List<String>.from(value as List),
        'Double' => (value as num).toDouble(),
        _ => value as Object,
      };
    } catch (_) {
      return _unreadable(key, type);
    }
  }

  Object? _unreadable(String key, String? type) {
    unreadableKeys.add(key);
    return type == 'String' ? unreadableMarker : null;
  }

  Future<Map<String, Object>> _openAll(Map<String, Object> raw) async {
    final out = <String, Object>{};
    for (final e in raw.entries) {
      final v = isEncrypted(e.value)
          ? await _open(e.key, e.value as String)
          : e.value;
      if (v != null) out[e.key] = v;
    }
    return out;
  }

  /// Encrypts values saved before encryption existed. Returns how many.
  Future<int> encryptPlainValues() async {
    if (_key == null) return 0;
    final raw = await inner.getAll();
    var count = 0;
    for (final e in raw.entries) {
      if (isEncrypted(e.value)) continue;
      final type = _typeOf(e.value);
      if (type == null) continue;
      await setValue(type, e.key, e.value);
      count++;
    }
    return count;
  }

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    unreadableKeys.remove(key);
    if (_key == null) return inner.setValue(valueType, key, value);
    return inner.setValue('String', key, await _seal(valueType, key, value));
  }

  @override
  Future<bool> remove(String key) {
    unreadableKeys.remove(key);
    return inner.remove(key);
  }

  @override
  Future<bool> clear() {
    unreadableKeys.clear();
    return inner.clear();
  }

  @override
  Future<bool> clearWithPrefix(String prefix) => clearWithParameters(
    ClearParameters(filter: PreferencesFilter(prefix: prefix)),
  );

  @override
  Future<bool> clearWithParameters(ClearParameters parameters) {
    unreadableKeys.removeWhere((k) => k.startsWith(parameters.filter.prefix));
    return inner.clearWithParameters(parameters);
  }

  @override
  Future<Map<String, Object>> getAll() async => _openAll(await inner.getAll());

  @override
  Future<Map<String, Object>> getAllWithPrefix(String prefix) =>
      getAllWithParameters(
        GetAllParameters(filter: PreferencesFilter(prefix: prefix)),
      );

  @override
  Future<Map<String, Object>> getAllWithParameters(
    GetAllParameters parameters,
  ) async => _openAll(await inner.getAllWithParameters(parameters));
}

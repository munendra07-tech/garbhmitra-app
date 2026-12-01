import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/logic/backup.dart';
import 'package:garbhmitra/logic/backup_lock.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late String plain;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({
      'medication_entries_v1': '[{"name":"Folic acid"}]',
      'food_at_home_v1': ['Rice'],
    });
    plain = await Backup.create(now: DateTime(2026, 11, 11));
  });

  test('the right password opens the copy unchanged', () async {
    final locked = await BackupLock.protectNow(plain, 'mango-tree-42');
    expect(BackupLock.isProtected(locked), isTrue);
    expect(locked, isNot(contains('Folic')));
    expect(locked, isNot(contains('Rice')));
    final opened = await BackupLock.unprotectNow(locked, 'mango-tree-42');
    expect(opened, plain);
    expect(Backup.read(opened).values['food_at_home_v1'], ['Rice']);
  });

  test('two copies with the same password look different', () async {
    final a = jsonDecode(await BackupLock.protectNow(plain, 'mango-tree-42'));
    final b = jsonDecode(await BackupLock.protectNow(plain, 'mango-tree-42'));
    expect(a['data'], isNot(b['data']));
    expect(a['kdf']['salt'], isNot(b['kdf']['salt']));
  });

  test('a wrong password does not open it', () async {
    final locked = await BackupLock.protectNow(plain, 'mango-tree-42');
    await expectLater(
      BackupLock.unprotectNow(locked, 'mango-tree-43'),
      throwsA(isA<WrongPasswordException>()),
    );
  });

  test('a changed file does not open', () async {
    final d = jsonDecode(await BackupLock.protectNow(plain, 'pw-12345678'));
    final bytes = base64Decode(d['data'] as String);
    bytes[20] ^= 1;
    d['data'] = base64Encode(bytes);
    await expectLater(
      BackupLock.unprotectNow(jsonEncode(d), 'pw-12345678'),
      throwsA(isA<WrongPasswordException>()),
    );
  });

  test('damaged or strange files are refused, not run', () async {
    final d = jsonDecode(await BackupLock.protectNow(plain, 'pw-12345678'));
    d['kdf']['memoryKiB'] = 999999999;
    await expectLater(
      BackupLock.unprotectNow(jsonEncode(d), 'pw-12345678'),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      BackupLock.unprotectNow('not json', 'pw-12345678'),
      throwsA(isA<FormatException>()),
    );
  });

  test('plain copies are not mistaken for protected ones', () {
    expect(BackupLock.isProtected(plain), isFalse);
    expect(BackupLock.isProtected('hello'), isFalse);
  });

  test(
    'older app versions refuse a protected copy, changing nothing',
    () async {
      final locked = await BackupLock.protectNow(plain, 'pw-12345678');
      expect(Backup.read(locked).problem, BackupProblem.newerVersion);
    },
  );

  test('the real lock works in a background isolate', () async {
    const lock = BackupLock();
    final locked = await lock.protect(plain, 'mango-tree-42');
    expect(await lock.unprotect(locked, 'mango-tree-42'), plain);
  });
}

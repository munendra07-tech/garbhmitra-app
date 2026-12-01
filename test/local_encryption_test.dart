import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/food_choices_store.dart';
import 'package:garbhmitra/data/local_encryption.dart';
import 'package:garbhmitra/data/medication_entry.dart';
import 'package:garbhmitra/data/medication_store.dart';
import 'package:garbhmitra/logic/backup.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

/// Keeps the key in memory instead of Android's key store.
class _FakeKeyStore implements LocalKeyStore {
  List<int>? key;
  bool fail = false;
  bool forgetWrites = false;
  int writes = 0;

  @override
  Future<List<int>?> read() async {
    if (fail) throw Exception('key store broken');
    return key;
  }

  @override
  Future<void> write(List<int> k) async {
    if (fail) throw Exception('key store broken');
    writes++;
    if (!forgetWrites) key = List.of(k);
  }
}

/// The raw values as the phone's storage holds them.
Future<Map<String, Object>> _raw() {
  final s = SharedPreferencesStorePlatform.instance;
  final inner = s is EncryptedPreferencesStore ? s.inner : s;
  return inner.getAll();
}

MedicationEntry _medicine(String name) => MedicationEntry(
  id: 'm1',
  name: name,
  instructions: 'As written on the prescription',
  reason: 'Told by doctor',
  prescribedBy: 'Dr Sample',
  createdAt: DateTime(2026, 11, 1),
);

void main() {
  late _FakeKeyStore keys;

  setUp(() {
    LocalEncryption.debugReset();
    SharedPreferences.setMockInitialValues({});
    keys = _FakeKeyStore();
  });

  tearDown(LocalEncryption.debugReset);

  test('every kind of value is stored encrypted and reads back', () async {
    await LocalEncryption.install(keyStore: keys);
    expect(LocalEncryption.active, isTrue);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('text', 'Iron tablet after lunch');
    await prefs.setStringList('list', ['Rice', 'Toor dal']);
    await prefs.setBool('flag', true);
    await prefs.setInt('count', 7);
    await prefs.setDouble('size', 1.5);

    final raw = await _raw();
    for (final v in raw.values) {
      expect(EncryptedPreferencesStore.isEncrypted(v), isTrue, reason: '$v');
    }
    expect(raw.toString(), isNot(contains('Iron')));
    expect(raw.toString(), isNot(contains('Toor')));

    // Read again from storage, as after an app restart.
    SharedPreferences.resetStatic();
    final again = await SharedPreferences.getInstance();
    expect(again.getString('text'), 'Iron tablet after lunch');
    expect(again.getStringList('list'), ['Rice', 'Toor dal']);
    expect(again.getBool('flag'), isTrue);
    expect(again.getInt('count'), 7);
    expect(again.getDouble('size'), 1.5);
  });

  test(
    'data saved before encryption is encrypted silently, unchanged',
    () async {
      SharedPreferences.setMockInitialValues({
        'pregnancy_date_v1': '2026-09-01',
        'food_at_home_v1': ['Rice', 'Toor dal'],
      });
      await MedicationStore.save([_medicine('Folic acid')]);
      SharedPreferences.resetStatic();

      await LocalEncryption.install(keyStore: keys);
      final raw = await _raw();
      expect(raw.values.every(EncryptedPreferencesStore.isEncrypted), isTrue);

      SharedPreferences.resetStatic();
      final meds = await MedicationStore.load();
      expect(meds.hadProblem, isFalse);
      expect(meds.entries.single.name, 'Folic acid');
      expect((await FoodChoicesStore.load()).atHome, {'Rice', 'Toor dal'});
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('pregnancy_date_v1'), '2026-09-01');
    },
  );

  test('a lost key never makes a new key over encrypted data', () async {
    await LocalEncryption.install(keyStore: keys);
    await MedicationStore.save([_medicine('Calcium')]);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('food_at_home_v1', ['Rice']);

    // Next start: the key store has lost the key.
    LocalEncryption.debugReset();
    SharedPreferences.resetStatic();
    keys.key = null;
    final writesBefore = keys.writes;
    await LocalEncryption.install(keyStore: keys);

    expect(keys.writes, writesBefore, reason: 'no new key may be made');
    expect(LocalEncryption.active, isFalse);
    // The medicine list shows its usual "could not be read" state (which
    // locks editing) instead of looking empty.
    final meds = await MedicationStore.load();
    expect(meds.hadProblem, isTrue);
    expect(meds.entries, isEmpty);
    expect(
      LocalEncryption.unreadableKeys,
      containsAll(['flutter.medication_entries_v1', 'flutter.food_at_home_v1']),
    );
    // The encrypted values are still kept, not deleted.
    final raw = await _raw();
    expect(
      EncryptedPreferencesStore.isEncrypted(
        raw['flutter.medication_entries_v1'],
      ),
      isTrue,
    );
  });

  test('the old key coming back opens the data again', () async {
    await LocalEncryption.install(keyStore: keys);
    await MedicationStore.save([_medicine('Calcium')]);
    final saved = List.of(keys.key!);

    LocalEncryption.debugReset();
    SharedPreferences.resetStatic();
    keys.key = null;
    await LocalEncryption.install(keyStore: keys);
    expect((await MedicationStore.load()).hadProblem, isTrue);

    LocalEncryption.debugReset();
    SharedPreferences.resetStatic();
    keys.key = saved;
    await LocalEncryption.install(keyStore: keys);
    final meds = await MedicationStore.load();
    expect(meds.hadProblem, isFalse);
    expect(meds.entries.single.name, 'Calcium');
  });

  test(
    'a broken key store leaves the app working without encryption',
    () async {
      SharedPreferences.setMockInitialValues({
        'pregnancy_date_v1': '2026-09-01',
      });
      keys.fail = true;
      await LocalEncryption.install(keyStore: keys);
      expect(LocalEncryption.active, isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('pregnancy_date_v1'), '2026-09-01');
      await prefs.setString('note', 'still saved');
      expect((await _raw())['flutter.note'], 'still saved');
    },
  );

  test('a key that was not really saved is never used', () async {
    keys.forgetWrites = true;
    await LocalEncryption.install(keyStore: keys);
    expect(LocalEncryption.active, isFalse);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('note', 'readable after restart');
    expect((await _raw())['flutter.note'], 'readable after restart');
  });

  test('a value copied to another key does not open', () async {
    await LocalEncryption.install(keyStore: keys);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('a', 'secret');
    final s =
        SharedPreferencesStorePlatform.instance as EncryptedPreferencesStore;
    final raw = await s.inner.getAll();
    await s.inner.setValue('String', 'flutter.b', raw['flutter.a']!);
    SharedPreferences.resetStatic();
    final again = await SharedPreferences.getInstance();
    expect(again.getString('a'), 'secret');
    expect(again.getString('b'), EncryptedPreferencesStore.unreadableMarker);
  });

  test('Save a copy is still the readable file, and Restore works', () async {
    await LocalEncryption.install(keyStore: keys);
    await MedicationStore.save([_medicine('Folic acid')]);
    final text = await Backup.create(now: DateTime(2026, 11, 11));
    expect(text, contains('Folic acid'));
    expect(jsonDecode(text)['app'], 'GarbhMitra');

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    final read = Backup.read(text);
    expect(read.ok, isTrue);
    await Backup.restore(read.values, cancelNotifications: () async {});
    SharedPreferences.resetStatic();
    expect((await MedicationStore.load()).entries.single.name, 'Folic acid');
    expect(
      (await _raw()).values.every(EncryptedPreferencesStore.isEncrypted),
      isTrue,
    );
  });

  test('Delete all clears encrypted data too', () async {
    await LocalEncryption.install(keyStore: keys);
    await MedicationStore.save([_medicine('Calcium')]);
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    expect(await _raw(), isEmpty);
  });

  test('Android backup and phone-to-phone transfer are switched off', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:allowBackup="false"'));
    expect(manifest, contains('@xml/data_extraction_rules'));
    final rules = File('android/app/src/main/res/xml/data_extraction_rules.xml')
        .readAsStringSync();
    for (final section in ['cloud-backup', 'device-transfer']) {
      expect(rules, contains('<$section>'));
    }
    expect(
      RegExp('<exclude domain="sharedpref" path="." />').allMatches(rules),
      hasLength(2),
    );
    expect(rules, isNot(contains('<include')));
  });
}

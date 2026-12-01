import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garbhmitra/data/medication_entry.dart';
import 'package:garbhmitra/data/medication_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('nothing saved gives an empty list and no problem', () async {
    final r = await MedicationStore.load();
    expect(r.entries, isEmpty);
    expect(r.hadProblem, isFalse);
  });

  test('saved entries load back exactly', () async {
    final entry = MedicationEntry(
      id: '1',
      name: 'Sample medicine',
      instructions: 'As written on prescription\nsecond line',
      createdAt: DateTime(2026, 10, 1),
    );
    await MedicationStore.save([entry]);
    final r = await MedicationStore.load();
    expect(r.hadProblem, isFalse);
    expect(r.entries.length, 1);
    expect(r.entries.first.instructions,
        'As written on prescription\nsecond line');
  });

  test('corrupt data is reported and not hidden', () async {
    SharedPreferences.setMockInitialValues(
        {'medication_entries_v1': 'not valid json'});
    final r = await MedicationStore.load();
    expect(r.entries, isEmpty);
    expect(r.hadProblem, isTrue);
  });

  test('loading corrupt data does not overwrite it', () async {
    SharedPreferences.setMockInitialValues(
        {'medication_entries_v1': 'not valid json'});
    await MedicationStore.load();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('medication_entries_v1'), 'not valid json');
  });

  test('an entry with no name is skipped and flagged', () async {
    SharedPreferences.setMockInitialValues({
      'medication_entries_v1':
          '[{"id":"1","name":"","instructions":"x","source":"other"}]'
    });
    final r = await MedicationStore.load();
    expect(r.entries, isEmpty);
    expect(r.hadProblem, isTrue);
  });
}

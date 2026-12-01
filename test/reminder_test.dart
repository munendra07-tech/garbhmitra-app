import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garbhmitra/data/reminder_entry.dart';
import 'package:garbhmitra/data/reminder_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('valid times are accepted', () {
    expect(ReminderEntry.validateTime(hour: 0, minute: 0), isNull);
    expect(ReminderEntry.validateTime(hour: 23, minute: 59), isNull);
  });

  test('invalid times are rejected', () {
    expect(ReminderEntry.validateTime(hour: 24, minute: 0), isNotNull);
    expect(ReminderEntry.validateTime(hour: -1, minute: 0), isNotNull);
    expect(ReminderEntry.validateTime(hour: 8, minute: 60), isNotNull);
  });

  test('new ids fit the Android notification id range', () {
    final id = ReminderEntry.newId();
    expect(id, greaterThan(0));
    expect(id, lessThanOrEqualTo(2147483647));
  });

  test('deleting a medicine removes only its reminders', () {
    final all = [
      const ReminderEntry(id: 1, medicationId: 'a', hour: 8, minute: 0),
      const ReminderEntry(id: 2, medicationId: 'b', hour: 9, minute: 0),
      const ReminderEntry(id: 3, medicationId: 'a', hour: 20, minute: 0),
    ];
    final left = ReminderEntry.withoutMedication(all, 'a');
    expect(left.length, 1);
    expect(left.first.medicationId, 'b');
  });

  test('turning off keeps the time', () {
    const r = ReminderEntry(id: 1, medicationId: 'a', hour: 8, minute: 30);
    final off = r.copyWith(enabled: false);
    expect(off.enabled, isFalse);
    expect(off.hour, 8);
    expect(off.minute, 30);
  });

  test('saved reminders load back exactly', () async {
    const r = ReminderEntry(id: 5, medicationId: 'a', hour: 7, minute: 15);
    await ReminderStore.save([r]);
    final result = await ReminderStore.load();
    expect(result.hadProblem, isFalse);
    expect(result.entries.length, 1);
    expect(result.entries.first.hour, 7);
    expect(result.entries.first.minute, 15);
  });

  test('corrupt data is reported and not overwritten', () async {
    SharedPreferences.setMockInitialValues(
        {'reminder_entries_v1': 'not valid json'});
    final result = await ReminderStore.load();
    expect(result.entries, isEmpty);
    expect(result.hadProblem, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('reminder_entries_v1'), 'not valid json');
  });

  test('a reminder with an impossible time is skipped and flagged', () async {
    SharedPreferences.setMockInitialValues({
      'reminder_entries_v1':
          '[{"id":1,"medicationId":"a","hour":99,"minute":0,"enabled":true}]'
    });
    final result = await ReminderStore.load();
    expect(result.entries, isEmpty);
    expect(result.hadProblem, isTrue);
  });
}
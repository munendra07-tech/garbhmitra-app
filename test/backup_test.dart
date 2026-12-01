import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/appointment.dart';
import 'package:garbhmitra/data/appointment_store.dart';
import 'package:garbhmitra/data/personal_reminder.dart';
import 'package:garbhmitra/data/reminder_entry.dart';
import 'package:garbhmitra/data/reminder_store.dart';
import 'package:garbhmitra/logic/backup.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> fill() async {
    SharedPreferences.setMockInitialValues({
      'pregnancy_date_kind_v1': 'lmp',
      'pregnancy_date_v1': '2026-08-01',
      'food_at_home_v1': ['Rice', 'Toor dal'],
      'some_flag': true,
      'some_count': 3,
      'some_ratio': 1.5,
    });
    await ReminderStore.save(const [
      ReminderEntry(id: 5, medicationId: 'm1', hour: 8, minute: 30),
    ]);
    await PersonalReminderStore.save(const [
      PersonalReminder(
        id: 3,
        kind: PersonalReminderKind.water,
        hour: 10,
        minute: 0,
      ),
    ]);
    await AppointmentStore.save([
      Appointment(
        id: 'a1',
        title: 'Check-up',
        when: DateTime(2026, 12, 1, 10),
        notes: 'private',
        reminder: AppointmentReminder.dayBefore,
        notificationId: 9,
      ),
    ]);
  }

  test('a copy reads back with every value and type', () async {
    await fill();
    final text = await Backup.create(now: DateTime(2026, 11, 10, 9));
    final r = Backup.read(text);
    expect(r.ok, isTrue);
    expect(r.createdAt, DateTime(2026, 11, 10, 9));
    expect(r.values['pregnancy_date_v1'], '2026-08-01');
    expect(r.values['food_at_home_v1'], ['Rice', 'Toor dal']);
    expect(r.values['some_flag'], true);
    expect(r.values['some_count'], 3);
    expect(r.values['some_ratio'], 1.5);
  });

  test('restore replaces data and switches every reminder off', () async {
    await fill();
    final text = await Backup.create();
    // Different data on the "new phone".
    SharedPreferences.setMockInitialValues({'other_key': 'old'});
    var cancelled = false;
    await Backup.restore(
      Backup.read(text).values,
      cancelNotifications: () async => cancelled = true,
    );
    expect(cancelled, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('other_key'), isFalse);
    expect(prefs.getString('pregnancy_date_v1'), '2026-08-01');
    expect(prefs.getStringList('food_at_home_v1'), ['Rice', 'Toor dal']);

    final meds = await ReminderStore.load();
    expect(meds.entries.single.enabled, isFalse);
    final personal = await PersonalReminderStore.load();
    expect(personal.entries.single.enabled, isFalse);
    final appts = await AppointmentStore.load();
    expect(appts.entries.single.reminder, AppointmentReminder.none);
    expect(appts.entries.single.notes, 'private');
  });

  test('other files are refused and nothing is read', () {
    expect(Backup.read('hello').problem, BackupProblem.notBackup);
    expect(Backup.read('{"app":"Other"}').problem, BackupProblem.notBackup);
    expect(
      Backup.read(jsonEncode({'app': 'GarbhMitra', 'format': 99, 'data': {}}))
          .problem,
      BackupProblem.newerVersion,
    );
    expect(
      Backup.read(
        jsonEncode({
          'app': 'GarbhMitra',
          'format': 1,
          'data': {
            'k': {'t': 'i', 'v': 'not a number'},
          },
        }),
      ).problem,
      BackupProblem.damaged,
    );
  });

  test('file name has the date', () {
    expect(
      Backup.fileName(DateTime(2026, 3, 7)),
      'garbhmitra-backup-2026-03-07.json',
    );
  });
}

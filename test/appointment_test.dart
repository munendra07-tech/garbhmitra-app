import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garbhmitra/data/appointment.dart';
import 'package:garbhmitra/data/appointment_store.dart';
import 'package:garbhmitra/logic/appointment_reminder_logic.dart';

Appointment _appt({
  String title = 'Check-up at PHC',
  DateTime? when,
  AppointmentReminder reminder = AppointmentReminder.none,
  String? notes,
}) => Appointment(
  id: 'a1',
  title: title,
  when: when ?? DateTime(2026, 12, 10, 10, 30),
  notes: notes,
  reminder: reminder,
  notificationId: 123,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('validation', () {
    test('empty title is rejected', () {
      expect(
        Appointment.validate(title: '  ', when: DateTime(2026)),
        isNotNull,
      );
    });
    test('missing date is rejected', () {
      expect(Appointment.validate(title: 'Scan', when: null), isNotNull);
    });
    test('title and date are accepted', () {
      expect(Appointment.validate(title: 'Scan', when: DateTime(2026)), isNull);
    });
  });

  group('json', () {
    test('saves and loads back exactly', () {
      final a = _appt(
        reminder: AppointmentReminder.dayBefore,
        notes: 'Ask about\nleg cramps',
      );
      final b = Appointment.fromJson(a.toJson());
      expect(b.title, a.title);
      expect(b.when, a.when);
      expect(b.notes, 'Ask about\nleg cramps');
      expect(b.reminder, AppointmentReminder.dayBefore);
      expect(b.notificationId, 123);
      expect(b.isValid, isTrue);
    });
    test('unreadable date makes the entry invalid', () {
      final json = _appt().toJson()..['when'] = 'not a date';
      expect(Appointment.fromJson(json).isValid, isFalse);
    });
    test('unknown reminder value loads as none', () {
      final json = _appt().toJson()..['reminder'] = 'weird';
      expect(Appointment.fromJson(json).reminder, AppointmentReminder.none);
    });
  });

  group('store', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('nothing saved gives an empty list and no problem', () async {
      final r = await AppointmentStore.load();
      expect(r.entries, isEmpty);
      expect(r.hadProblem, isFalse);
    });
    test('saved entries load back', () async {
      await AppointmentStore.save([_appt()]);
      final r = await AppointmentStore.load();
      expect(r.entries.single.title, 'Check-up at PHC');
      expect(r.hadProblem, isFalse);
    });
    test('corrupt data is reported and not overwritten', () async {
      SharedPreferences.setMockInitialValues({'appointments_v1': 'oops'});
      final r = await AppointmentStore.load();
      expect(r.hadProblem, isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('appointments_v1'), 'oops');
    });
  });

  group('reminder time', () {
    final now = DateTime(2026, 12, 1, 9, 0);

    test('no reminder gives null', () {
      expect(AppointmentReminderLogic.reminderTime(_appt(), now), isNull);
    });
    test('day before is same time on the previous day', () {
      final t = AppointmentReminderLogic.reminderTime(
        _appt(reminder: AppointmentReminder.dayBefore),
        now,
      );
      expect(t, DateTime(2026, 12, 9, 10, 30));
    });
    test('day before works across the start of a month', () {
      final t = AppointmentReminderLogic.reminderTime(
        _appt(
          when: DateTime(2027, 1, 1, 8, 0),
          reminder: AppointmentReminder.dayBefore,
        ),
        now,
      );
      expect(t, DateTime(2026, 12, 31, 8, 0));
    });
    test('hour before', () {
      final t = AppointmentReminderLogic.reminderTime(
        _appt(reminder: AppointmentReminder.hourBefore),
        now,
      );
      expect(t, DateTime(2026, 12, 10, 9, 30));
    });
    test('a reminder time already passed gives null', () {
      final t = AppointmentReminderLogic.reminderTime(
        _appt(
          when: DateTime(2026, 12, 1, 9, 30),
          reminder: AppointmentReminder.hourBefore,
        ),
        now,
      );
      expect(t, isNull);
    });
  });

  group('reminder text', () {
    final en = lookupAppLocalizations(const Locale('en'));
    const when = '10 Dec 2026, 10:30 AM';

    test('includes title, date and time', () {
      expect(AppointmentReminderLogic.title(en), 'Appointment reminder');
      expect(
        AppointmentReminderLogic.body(en, _appt(), when),
        'You have an appointment: Check-up at PHC, 10 Dec 2026, 10:30 AM.',
      );
    });
    test('empty title still gives safe wording', () {
      expect(
        AppointmentReminderLogic.body(en, _appt(title: '  '), when),
        'You have an appointment on 10 Dec 2026, 10:30 AM.',
      );
    });
    test('never includes private notes', () {
      final body = AppointmentReminderLogic.body(
        en,
        _appt(notes: 'private question'),
        when,
      );
      expect(body.contains('private'), isFalse);
    });
    test('long titles are shortened', () {
      final body = AppointmentReminderLogic.body(
        en,
        _appt(title: 'x' * 100),
        when,
      );
      expect(body.contains('x' * 41), isFalse);
      expect(body.contains('...'), isTrue);
    });
  });
}

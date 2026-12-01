import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/appointment.dart';
import 'package:garbhmitra/data/medication_entry.dart';
import 'package:garbhmitra/data/personal_reminder.dart';
import 'package:garbhmitra/data/pregnancy_date_store.dart';
import 'package:garbhmitra/data/reminder_entry.dart';
import 'package:garbhmitra/logic/home_summary.dart';
import 'package:garbhmitra/logic/pregnancy_dates.dart';

final now = DateTime(2026, 11, 9, 10, 0);

Appointment _appt(String id, DateTime when) =>
    Appointment(id: id, title: 'Visit $id', when: when, notificationId: 1);

void main() {
  test('nothing saved gives an empty summary', () {
    final s = HomeSummary.from(now: now);
    expect(s.progress, isNull);
    expect(s.nextAppointment, isNull);
    expect(s.nextReminder, isNull);
  });

  test('week comes from the same calculation as the Timeline', () {
    final s = HomeSummary.from(
      now: now,
      date: PregnancyDateRecord(DateKind.lmp, DateTime(2026, 9, 1)),
    );
    expect(s.progress!.status, DatingStatus.ok);
    expect(s.progress!.weeks, 9);
    expect(s.progress!.days, 6);
  });

  test('a due date is handled too', () {
    final s = HomeSummary.from(
      now: now,
      date: PregnancyDateRecord(DateKind.dueDate, DateTime(2027, 6, 8)),
    );
    expect(s.progress!.weeks, 9);
  });

  test('next appointment is the earliest one not yet past', () {
    final s = HomeSummary.from(
      now: now,
      appointments: [
        _appt('late', DateTime(2026, 12, 1)),
        _appt('past', DateTime(2026, 11, 1)),
        _appt('soon', DateTime(2026, 11, 12)),
      ],
    );
    expect(s.nextAppointment!.id, 'soon');
  });

  test('next reminder is the soonest switched-on one', () {
    final s = HomeSummary.from(
      now: now,
      personal: const [
        PersonalReminder(
          id: 1,
          kind: PersonalReminderKind.water,
          hour: 9, // already past today, so tomorrow
          minute: 0,
        ),
        PersonalReminder(
          id: 2,
          kind: PersonalReminderKind.restBreak,
          hour: 11,
          minute: 0,
          enabled: false, // switched off, ignored
        ),
      ],
      medicineReminders: const [
        ReminderEntry(id: 3, medicationId: 'm1', hour: 14, minute: 30),
      ],
      medicines: [
        MedicationEntry(
          id: 'm1',
          name: 'Sample medicine',
          instructions: 'As written',
          createdAt: now,
        ),
      ],
    );
    expect(s.nextReminder!.kind, NextReminderKind.medicine);
    expect(s.nextReminder!.text, 'Sample medicine');
    expect(s.nextReminder!.at, DateTime(2026, 11, 9, 14, 30));
  });

  test('a reminder already past today moves to tomorrow', () {
    final s = HomeSummary.from(
      now: now,
      personal: const [
        PersonalReminder(
          id: 1,
          kind: PersonalReminderKind.water,
          hour: 9,
          minute: 0,
        ),
      ],
    );
    expect(s.nextReminder!.at, DateTime(2026, 11, 10, 9, 0));
  });
}

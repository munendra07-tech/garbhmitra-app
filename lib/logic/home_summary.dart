// Works out what the home screen shows: the pregnancy week (from the saved
// date, using the same calculation as the Timeline), the next appointment
// and the next reminder. It only reads what the user has saved; it adds no
// medical content.

import '../data/appointment.dart';
import '../data/appointment_store.dart';
import '../data/medication_entry.dart';
import '../data/medication_store.dart';
import '../data/personal_reminder.dart';
import '../data/pregnancy_date_store.dart';
import '../data/reminder_entry.dart';
import '../data/reminder_store.dart';
import 'pregnancy_dates.dart';
import 'reminder_schedule.dart';

enum NextReminderKind { water, restBreak, walk, custom, medicine }

class NextReminder {
  final NextReminderKind kind;

  /// Own words (custom) or medicine name (medicine). Null otherwise.
  final String? text;
  final DateTime at;
  const NextReminder(this.kind, this.text, this.at);
}

class HomeSummary {
  /// Null when no date is saved.
  final PregnancyProgress? progress;
  final Appointment? nextAppointment;
  final NextReminder? nextReminder;

  const HomeSummary({this.progress, this.nextAppointment, this.nextReminder});

  static const empty = HomeSummary();

  /// Pure calculation from saved data, so it can be tested without storage.
  static HomeSummary from({
    required DateTime now,
    PregnancyDateRecord? date,
    List<Appointment> appointments = const [],
    List<PersonalReminder> personal = const [],
    List<ReminderEntry> medicineReminders = const [],
    List<MedicationEntry> medicines = const [],
  }) {
    PregnancyProgress? progress;
    if (date != null) {
      progress = date.kind == DateKind.lmp
          ? PregnancyDates.fromLmp(date.date, now)
          : PregnancyDates.fromDueDate(date.date, now);
    }

    final upcoming = appointments.where((a) => !a.when.isBefore(now)).toList()
      ..sort((a, b) => a.when.compareTo(b.when));

    final candidates = <NextReminder>[];
    for (final r in personal.where((r) => r.enabled)) {
      final at = ReminderSchedule.nextOccurrence(now, r.hour, r.minute);
      switch (r.kind) {
        case PersonalReminderKind.water:
          candidates.add(NextReminder(NextReminderKind.water, null, at));
        case PersonalReminderKind.restBreak:
          candidates.add(NextReminder(NextReminderKind.restBreak, null, at));
        case PersonalReminderKind.walk:
          candidates.add(NextReminder(NextReminderKind.walk, null, at));
        case PersonalReminderKind.custom:
          candidates.add(NextReminder(NextReminderKind.custom, r.label, at));
      }
    }
    final names = {for (final m in medicines) m.id: m.name};
    for (final r in medicineReminders.where((r) => r.enabled)) {
      final at = ReminderSchedule.nextOccurrence(now, r.hour, r.minute);
      candidates.add(
        NextReminder(NextReminderKind.medicine, names[r.medicationId], at),
      );
    }
    candidates.sort((a, b) => a.at.compareTo(b.at));

    return HomeSummary(
      progress: progress,
      nextAppointment: upcoming.isEmpty ? null : upcoming.first,
      nextReminder: candidates.isEmpty ? null : candidates.first,
    );
  }

  /// Reads everything from the phone. Unreadable sections are simply left
  /// out here; each section's own screen reports the problem.
  static Future<HomeSummary> load({DateTime? now}) async {
    final date = await PregnancyDateStore.load();
    final appts = await AppointmentStore.load();
    final personal = await PersonalReminderStore.load();
    final rems = await ReminderStore.load();
    final meds = await MedicationStore.load();
    return from(
      now: now ?? DateTime.now(),
      date: date.record,
      appointments: appts.entries,
      personal: personal.entries,
      medicineReminders: rems.entries,
      medicines: meds.entries,
    );
  }
}

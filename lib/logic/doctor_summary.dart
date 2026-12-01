// "Summary for my doctor": what the user typed into GarbhMitra, gathered
// on one page to show or send to her doctor, nurse or ASHA worker.
// Pure function so it can be tested. Safety rules (tested):
// - only her own entries, shown exactly as she typed them;
// - medicines exactly as written, never changed or explained;
// - readings with their numbers and units only, never "normal" or "high";
// - it says plainly that it is not a medical record;
// - appointment notes stay private (only title and time are shown).

import '../data/appointment.dart';
import '../data/doctor_question.dart';
import '../data/medication_entry.dart';
import '../data/pregnancy_date_store.dart';
import '../data/reading.dart';
import '../data/reminder_entry.dart';
import '../l10n/app_localizations.dart';
import 'pregnancy_dates.dart';
import 'reading_text.dart';

class DoctorSummaryOptions {
  final bool dates;
  final bool appointments;
  final bool medicines;
  final bool questions;
  final bool readings;
  const DoctorSummaryOptions({
    this.dates = true,
    this.appointments = true,
    this.medicines = true,
    this.questions = true,
    this.readings = true,
  });
}

class DoctorSummary {
  /// How many recent readings are included.
  static const int maxReadings = 20;

  static String build({
    required AppLocalizations t,
    required DoctorSummaryOptions options,
    required DateTime now,
    required String Function(DateTime) formatDate,
    required String Function(DateTime) formatDateTime,
    required String Function(int hour, int minute) formatTime,
    PregnancyDateRecord? date,
    PregnancyProgress? progress,
    List<Appointment> appointments = const [],
    List<MedicationEntry> medicines = const [],
    List<ReminderEntry> reminders = const [],
    List<DoctorQuestion> questions = const [],
    List<Reading> readings = const [],
  }) {
    final lines = <String>[t.doctorHeader];

    if (options.dates && date != null) {
      lines.add('');
      lines.add(
        date.kind == DateKind.lmp
            ? t.myDataLmpOn(formatDate(date.date))
            : t.myDataDueOn(formatDate(date.date)),
      );
      if (progress != null &&
          progress.status == DatingStatus.ok &&
          progress.weeks != null) {
        lines.add(t.doctorLineWeek(progress.weeks!));
      }
    }

    final upcoming = appointments.where((a) => !a.when.isBefore(now)).toList()
      ..sort((a, b) => a.when.compareTo(b.when));
    if (options.appointments && upcoming.isNotEmpty) {
      lines.add('');
      lines.add(t.doctorAppointmentsHeader);
      for (final a in upcoming) {
        lines.add(t.doctorLineAppointment(a.title, formatDateTime(a.when)));
      }
    }

    if (options.medicines && medicines.isNotEmpty) {
      lines.add('');
      lines.add(t.doctorMedicinesHeader);
      for (final m in medicines) {
        lines.add(t.doctorLineMedicine(m.name, m.instructions));
        final reason = m.reason?.trim() ?? '';
        if (reason.isNotEmpty) lines.add(t.doctorLineMedicineReason(reason));
        final by = m.prescribedBy?.trim() ?? '';
        if (by.isNotEmpty) lines.add(t.doctorLineMedicinePrescriber(by));
        final times =
            reminders.where((r) => r.medicationId == m.id && r.enabled).toList()
              ..sort(
                (a, b) =>
                    (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
              );
        if (times.isNotEmpty) {
          lines.add(
            t.doctorLineMedicineTimes(
              times.map((r) => formatTime(r.hour, r.minute)).join(', '),
            ),
          );
        }
      }
    }

    final open = questions.where((q) => !q.asked).toList();
    if (options.questions && open.isNotEmpty) {
      lines.add('');
      lines.add(t.doctorQuestionsHeader);
      for (final q in open) {
        lines.add(t.doctorLineQuestion(q.text));
      }
    }

    if (options.readings && readings.isNotEmpty) {
      final recent = [...readings]
        ..sort((a, b) => b.takenAt.compareTo(a.takenAt));
      lines.add('');
      lines.add(t.doctorReadingsHeader);
      for (final r in recent.take(maxReadings)) {
        final line = t.doctorLineReading(
          formatDateTime(r.takenAt),
          ReadingText.kindName(t, r.kind),
          ReadingText.value(t, r),
        );
        lines.add(r.note.isEmpty ? line : '$line (${r.note})');
      }
    }

    if (lines.length == 1) {
      lines.add('');
      lines.add(t.doctorNothing);
    }
    return lines.join('\n');
  }
}

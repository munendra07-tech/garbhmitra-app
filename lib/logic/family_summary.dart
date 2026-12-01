// Builds the short message a user can send to her family. Pure function so
// it can be tested. Safety rules (tested):
// - never includes medicines, appointment notes, questions or food ticks;
// - always ends with the emergency line;
// - the due date is labelled as an estimate.

import '../data/appointment.dart';
import '../data/birth_plan.dart';
import '../l10n/app_localizations.dart';
import 'pregnancy_dates.dart';

class FamilySummaryOptions {
  final bool pregnancy;
  final bool appointment;
  final bool plan;
  final bool contacts;
  const FamilySummaryOptions({
    this.pregnancy = true,
    this.appointment = true,
    this.plan = true,
    this.contacts = true,
  });
}

class FamilySummary {
  /// [formatDate] and [formatDateTime] turn dates into words for the
  /// phone's language; [roleName] names a contact's role.
  static String build({
    required AppLocalizations t,
    required FamilySummaryOptions options,
    required String Function(DateTime) formatDate,
    required String Function(DateTime) formatDateTime,
    required String Function(ContactRole) roleName,
    required String emergencyNumber,
    PregnancyProgress? progress,
    Appointment? nextAppointment,
    BirthPlan plan = const BirthPlan(),
    List<SavedContact> contacts = const [],
  }) {
    final lines = <String>[t.familyMessageHeader];

    if (options.pregnancy &&
        progress != null &&
        progress.status == DatingStatus.ok &&
        progress.weeks != null &&
        progress.dueDate != null) {
      lines.add(
        t.familyLineWeek(progress.weeks!, formatDate(progress.dueDate!)),
      );
    }

    if (options.appointment && nextAppointment != null) {
      final a = nextAppointment;
      final place = a.place?.trim() ?? '';
      lines.add(
        place.isEmpty
            ? t.familyLineAppointment(a.title, formatDateTime(a.when))
            : t.familyLineAppointmentPlace(
                a.title,
                formatDateTime(a.when),
                place,
              ),
      );
    }

    if (options.plan && !plan.isEmpty) {
      void add(String value, String Function(String) line) {
        if (value.trim().isNotEmpty) lines.add(line(value.trim()));
      }

      add(plan.hospital, t.familyLineHospital);
      add(plan.hospitalAddress, t.familyLineAddress);
      add(plan.transport, t.familyLineTransport);
      add(plan.companion, t.familyLineCompanion);
      add(plan.homeCare, t.familyLineHomeCare);
      add(plan.otherNotes, t.familyLineOther);
    }

    if (options.contacts && contacts.isNotEmpty) {
      lines.add(t.familyContactsHeader);
      for (final c in contacts) {
        lines.add(t.familyLineContact(roleName(c.role), c.name, c.phone));
      }
    }

    lines.add(t.familyLineEmergency(emergencyNumber));
    return lines.join('\n');
  }
}

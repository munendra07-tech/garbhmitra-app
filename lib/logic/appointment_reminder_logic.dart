// Works out when an appointment reminder fires, and what it says.
// RULES: it only uses the date, time and title the user entered. The text
// never includes the user's private notes and never gives advice.
// The wording comes from lib/l10n (apptReminderTitle, apptReminderBody,
// apptReminderBodyNoTitle).

import '../data/appointment.dart';
import '../l10n/app_localizations.dart';

class AppointmentReminderLogic {
  static const int maxTitleLength = 40;

  static String title(AppLocalizations t) => t.apptReminderTitle;

  /// When the reminder should fire, or null if there is no reminder or
  /// that moment is not after [now].
  static DateTime? reminderTime(Appointment a, DateTime now) {
    final DateTime t;
    switch (a.reminder) {
      case AppointmentReminder.none:
        return null;
      case AppointmentReminder.dayBefore:
        t = DateTime(
          a.when.year,
          a.when.month,
          a.when.day - 1,
          a.when.hour,
          a.when.minute,
        );
      case AppointmentReminder.hourBefore:
        t = a.when.subtract(const Duration(hours: 1));
    }
    return t.isAfter(now) ? t : null;
  }

  /// Fixed wording. Only the title and [when] (the date and time, already
  /// written in the phone's language) are inserted. Never the notes.
  static String body(AppLocalizations t, Appointment a, String when) {
    final name = _short(a.title);
    if (name.isEmpty) return t.apptReminderBodyNoTitle(when);
    return t.apptReminderBody(name, when);
  }

  static String _short(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.length <= maxTitleLength) return cleaned;
    return '${cleaned.substring(0, maxTitleLength).trim()}...';
  }
}

// Builds the text of a medicine reminder.
// RULES: the text never contains the instructions or any dose, and never
// gives advice. It only points the user back to their own prescription.
// The wording comes from lib/l10n (medReminderTitle, medReminderBody,
// medReminderBodyNoName); this file only inserts a cleaned medicine name.

import '../l10n/app_localizations.dart';

class ReminderText {
  static const int maxNameLength = 40;

  static String title(AppLocalizations t) => t.medReminderTitle;

  /// Fixed wording. Only the medicine name the user typed is inserted.
  static String body(AppLocalizations t, String medicineName) {
    final name = cleanName(medicineName);
    if (name.isEmpty) return t.medReminderBodyNoName;
    return t.medReminderBody(name);
  }

  /// Removes extra spaces and line breaks, and shortens long names.
  static String cleanName(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.length <= maxNameLength) return cleaned;
    return '${cleaned.substring(0, maxNameLength).trim()}...';
  }
}

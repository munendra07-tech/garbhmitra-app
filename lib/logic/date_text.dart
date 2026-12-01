// Shows dates and times in the phone's language.
// English looks like "1 Sep 2026" and "10:30 AM", as before. Other
// languages use their own month names and time style once a translation
// for that language is added (see lib/l10n).

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateText {
  /// For example "1 Sep 2026" in English.
  static String date(BuildContext context, DateTime d) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat('d MMM y', locale).format(d);
  }

  /// For example "10:30 AM" in English (uses the phone's 12/24-hour style
  /// where the language has one).
  static String time(BuildContext context, int hour, int minute) =>
      MaterialLocalizations.of(context)
          .formatTimeOfDay(TimeOfDay(hour: hour, minute: minute));

  /// Date and time together, for example "1 Sep 2026, 10:30 AM".
  static String dateTime(BuildContext context, DateTime d) =>
      '${date(context, d)}, ${time(context, d.hour, d.minute)}';
}

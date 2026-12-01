// Works out when a daily reminder should next fire.
// It only repeats the time the user chose. It never invents a time.

class ReminderSchedule {
  /// The next moment at hour:minute that is strictly after [now].
  static DateTime nextOccurrence(DateTime now, int hour, int minute) {
    final today = DateTime(now.year, now.month, now.day, hour, minute);
    if (today.isAfter(now)) return today;
    return DateTime(now.year, now.month, now.day + 1, hour, minute);
  }

  /// The next moment at hour:minute on [weekday] (1 = Monday ... 7 = Sunday)
  /// that is strictly after [now].
  static DateTime nextWeekdayOccurrence(
    DateTime now,
    int weekday,
    int hour,
    int minute,
  ) {
    final ahead = ((weekday - now.weekday) % 7 + 7) % 7;
    final candidate = DateTime(now.year, now.month, now.day + ahead, hour, minute);
    if (candidate.isAfter(now)) return candidate;
    return DateTime(now.year, now.month, now.day + ahead + 7, hour, minute);
  }

  /// The soonest time any of the [weekdays] reminders will ring, or null if
  /// no weekday is chosen.
  static DateTime? nextOnDays(
    DateTime now,
    Set<int> weekdays,
    int hour,
    int minute,
  ) {
    DateTime? best;
    for (final d in weekdays) {
      final c = nextWeekdayOccurrence(now, d, hour, minute);
      if (best == null || c.isBefore(best)) best = c;
    }
    return best;
  }
}
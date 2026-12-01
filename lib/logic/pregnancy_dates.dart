// Pregnancy date calculations.
// Uses the standard estimate: due date = first day of last menstrual
// period (LMP) + 280 days. A doctor's scan dating always takes priority.
enum DatingStatus { ok, futureDate, tooLongAgo }

class PregnancyProgress {
  final DatingStatus status;
  final int? weeks;
  final int? days;
  final DateTime? dueDate;

  const PregnancyProgress({
    required this.status,
    this.weeks,
    this.days,
    this.dueDate,
  });
}

class PregnancyDates {
  static const int pregnancyLengthDays = 280;
  static const int maxPlausibleDays = 294; // 42 weeks

  /// Works out weeks and days from the LMP date.
  static PregnancyProgress fromLmp(DateTime lmp, DateTime today) {
    final start = DateTime.utc(lmp.year, lmp.month, lmp.day);
    final now = DateTime.utc(today.year, today.month, today.day);
    final daysPregnant = now.difference(start).inDays;

    if (daysPregnant < 0) {
      return const PregnancyProgress(status: DatingStatus.futureDate);
    }
    if (daysPregnant > maxPlausibleDays) {
      return const PregnancyProgress(status: DatingStatus.tooLongAgo);
    }
    return PregnancyProgress(
      status: DatingStatus.ok,
      weeks: daysPregnant ~/ 7,
      days: daysPregnant % 7,
      dueDate: DateTime(lmp.year, lmp.month, lmp.day + pregnancyLengthDays),
    );
  }

  /// Works out weeks and days from a due date (for example from a scan).
  static PregnancyProgress fromDueDate(DateTime dueDate, DateTime today) {
    final lmp = DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day - pregnancyLengthDays,
    );
    return fromLmp(lmp, today);
  }
}
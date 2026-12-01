import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/logic/reminder_schedule.dart';

void main() {
  test('a time later today fires today', () {
    final next =
        ReminderSchedule.nextOccurrence(DateTime(2026, 10, 25, 7, 0), 8, 30);
    expect(next, DateTime(2026, 10, 25, 8, 30));
  });

  test('a time already passed fires tomorrow', () {
    final next =
        ReminderSchedule.nextOccurrence(DateTime(2026, 10, 25, 9, 0), 8, 30);
    expect(next, DateTime(2026, 10, 26, 8, 30));
  });

  test('exactly now fires tomorrow, not immediately', () {
    final next =
        ReminderSchedule.nextOccurrence(DateTime(2026, 10, 25, 8, 30), 8, 30);
    expect(next, DateTime(2026, 10, 26, 8, 30));
  });

  test('works across the end of a month', () {
    final next =
        ReminderSchedule.nextOccurrence(DateTime(2026, 10, 31, 23, 0), 8, 0);
    expect(next, DateTime(2026, 11, 1, 8, 0));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/logic/pregnancy_dates.dart';

void main() {
  final lmp = DateTime(2026, 1, 1);

  test('day zero is 0 weeks 0 days', () {
    final p = PregnancyDates.fromLmp(lmp, DateTime(2026, 1, 1));
    expect(p.status, DatingStatus.ok);
    expect(p.weeks, 0);
    expect(p.days, 0);
  });

  test('8 days after LMP is 1 week 1 day', () {
    final p = PregnancyDates.fromLmp(lmp, DateTime(2026, 1, 9));
    expect(p.weeks, 1);
    expect(p.days, 1);
  });

  test('due date is 280 days after LMP', () {
    final p = PregnancyDates.fromLmp(lmp, DateTime(2026, 1, 11));
    expect(p.dueDate, DateTime(2026, 10, 8));
  });

  test('a future LMP gives futureDate and no numbers', () {
    final p = PregnancyDates.fromLmp(DateTime(2026, 2, 1), DateTime(2026, 1, 1));
    expect(p.status, DatingStatus.futureDate);
    expect(p.weeks, isNull);
    expect(p.dueDate, isNull);
  });

  test('exactly 42 weeks is still accepted', () {
    final p = PregnancyDates.fromLmp(lmp, DateTime(2026, 10, 22));
    expect(p.status, DatingStatus.ok);
    expect(p.weeks, 42);
    expect(p.days, 0);
  });

  test('one day past 42 weeks gives tooLongAgo', () {
    final p = PregnancyDates.fromLmp(lmp, DateTime(2026, 10, 23));
    expect(p.status, DatingStatus.tooLongAgo);
    expect(p.weeks, isNull);
  });

  test('due date input gives the same weeks and days', () {
    final p = PregnancyDates.fromDueDate(DateTime(2026, 10, 8), DateTime(2026, 1, 11));
    expect(p.weeks, 1);
    expect(p.days, 3);
    expect(p.dueDate, DateTime(2026, 10, 8));
  });

  test('time of day does not change the result', () {
    final p = PregnancyDates.fromLmp(
      DateTime(2026, 1, 1, 23, 59),
      DateTime(2026, 1, 8, 0, 1),
    );
    expect(p.weeks, 1);
    expect(p.days, 0);
  });
}
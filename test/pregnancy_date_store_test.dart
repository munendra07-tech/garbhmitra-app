import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garbhmitra/data/pregnancy_date_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('nothing saved gives no date and no problem', () async {
    final r = await PregnancyDateStore.load();
    expect(r.record, isNull);
    expect(r.hadProblem, isFalse);
  });

  test('saved date loads back exactly, without time of day', () async {
    await PregnancyDateStore.save(
      PregnancyDateRecord(DateKind.dueDate, DateTime(2027, 3, 5, 23, 59)),
    );
    final r = await PregnancyDateStore.load();
    expect(r.hadProblem, isFalse);
    expect(r.record!.kind, DateKind.dueDate);
    expect(r.record!.date, DateTime(2027, 3, 5));
  });

  test('unreadable date is reported', () async {
    SharedPreferences.setMockInitialValues({
      'pregnancy_date_kind_v1': 'lmp',
      'pregnancy_date_v1': 'not a date',
    });
    final r = await PregnancyDateStore.load();
    expect(r.record, isNull);
    expect(r.hadProblem, isTrue);
  });

  test('unknown date type is reported', () async {
    SharedPreferences.setMockInitialValues({
      'pregnancy_date_kind_v1': 'weird',
      'pregnancy_date_v1': '2026-10-01',
    });
    final r = await PregnancyDateStore.load();
    expect(r.hadProblem, isTrue);
  });

  test('wrong data type is reported instead of crashing', () async {
    SharedPreferences.setMockInitialValues({'pregnancy_date_v1': 42});
    final r = await PregnancyDateStore.load();
    expect(r.record, isNull);
    expect(r.hadProblem, isTrue);
  });

  test('clear removes the saved date', () async {
    await PregnancyDateStore.save(
      PregnancyDateRecord(DateKind.lmp, DateTime(2026, 8, 1)),
    );
    await PregnancyDateStore.clear();
    final r = await PregnancyDateStore.load();
    expect(r.record, isNull);
    expect(r.hadProblem, isFalse);
  });
}

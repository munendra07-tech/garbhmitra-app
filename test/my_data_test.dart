import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garbhmitra/data/appointment.dart';
import 'package:garbhmitra/data/appointment_store.dart';
import 'package:garbhmitra/data/food_choices_store.dart';
import 'package:garbhmitra/data/food_content.dart';
import 'package:garbhmitra/data/medication_entry.dart';
import 'package:garbhmitra/data/medication_store.dart';
import 'package:garbhmitra/data/pregnancy_date_store.dart';
import 'package:garbhmitra/logic/my_data.dart';

Future<void> _fillEverything() async {
  await PregnancyDateStore.save(
    PregnancyDateRecord(DateKind.lmp, DateTime(2026, 9, 1)),
  );
  await FoodChoicesStore.save(
    const FoodChoices(DietType.containsEgg, {'Rice', 'Toor dal'}),
  );
  await MedicationStore.save([
    MedicationEntry(
      id: 'm1',
      name: 'Sample medicine',
      instructions: 'As written',
      createdAt: DateTime(2026, 10, 1),
    ),
  ]);
  await AppointmentStore.save([
    Appointment(
      id: 'a1',
      title: 'Check-up',
      when: DateTime(2026, 12, 1, 10),
      notificationId: 5,
    ),
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('nothing saved gives an empty summary', () async {
    final s = await MyData.load();
    expect(s.isEmpty, isTrue);
  });

  test('summary counts what is saved', () async {
    await _fillEverything();
    final s = await MyData.load();
    expect(s.pregnancyDate!.date, DateTime(2026, 9, 1));
    expect(s.diet, DietType.containsEgg);
    expect(s.foodTicks, 2);
    expect(s.medicines, 1);
    expect(s.appointments, 1);
    expect(s.unreadable, isEmpty);
    expect(s.isEmpty, isFalse);
  });

  test('unreadable sections are listed by name', () async {
    SharedPreferences.setMockInitialValues({
      'medication_entries_v1': 'broken',
      'appointments_v1': 'broken',
    });
    final s = await MyData.load();
    expect(s.unreadable, [MyDataSection.medicines, MyDataSection.appointments]);
    expect(s.isEmpty, isFalse);
  });

  test('delete all cancels notifications and removes everything', () async {
    await _fillEverything();
    await (await SharedPreferences.getInstance()).setString('x', 'old');
    var cancelled = false;
    await MyData.deleteAll(cancelNotifications: () async => cancelled = true);
    expect(cancelled, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);
    expect((await MyData.load()).isEmpty, isTrue);
  });

  test('also removes unreadable data', () async {
    SharedPreferences.setMockInitialValues({'appointments_v1': 'broken'});
    await MyData.deleteAll(cancelNotifications: () async {});
    expect((await MyData.load()).isEmpty, isTrue);
  });
}

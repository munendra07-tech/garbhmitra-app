import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/medication_store.dart';
import 'package:garbhmitra/data/personal_reminder.dart';
import 'package:garbhmitra/data/reading.dart';
import 'package:garbhmitra/logic/my_data.dart';
import 'package:garbhmitra/logic/showcase.dart';
import 'package:garbhmitra/screens/my_data_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

void main() {
  test('the normal app is not a showcase build', () {
    expect(kShowcase, isFalse);
  });

  test(
    'sample data fills every section, clearly fake, no reminders on',
    () async {
      SharedPreferences.setMockInitialValues({'app_language_v1': 'te'});
      await SampleData.fill(now: DateTime(2026, 11, 11));
      final s = await MyData.load();
      expect(s.pregnancyDate, isNotNull);
      expect(s.medicines, 1);
      expect(s.appointments, 2);
      expect(s.questions, 2);
      expect(s.readings, 3);
      expect(s.contacts, 4);
      expect(s.foodTicks, greaterThan(5));
      expect(s.unreadable, isEmpty);

      final med = (await MedicationStore.load()).entries.single;
      expect(med.name, startsWith('Example'));
      final reminders = (await PersonalReminderStore.load()).entries;
      expect(reminders.every((r) => !r.enabled), isTrue);
      expect((await ReadingStore.load()).hadProblem, isFalse);

      // The chosen language is kept.
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_language_v1'), 'te');
    },
  );

  testWidgets('My data offers sample data only when asked to', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(testApp(const MyDataScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Fill with sample data'), findsNothing);

    await tester.pumpWidget(testApp(const MyDataScreen(showSampleData: true)));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Fill with sample data'),
      200,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('Fill with sample data'), findsOneWidget);
  });
}

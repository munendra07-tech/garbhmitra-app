import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garbhmitra/data/appointment.dart';
import 'package:garbhmitra/data/appointment_store.dart';
import 'package:garbhmitra/screens/appointment_screen.dart';

import 'test_app.dart';

void main() {
  testWidgets('empty list shows a hint and an Add button', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(testApp(const AppointmentScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('No upcoming appointments'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
  });

  testWidgets('upcoming and past appointments are shown separately', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final now = DateTime.now();
    await AppointmentStore.save([
      Appointment(
        id: '1',
        title: 'Future scan',
        when: now.add(const Duration(days: 10)),
        notificationId: 1,
      ),
      Appointment(
        id: '2',
        title: 'Old check-up',
        when: now.subtract(const Duration(days: 10)),
        notificationId: 2,
      ),
    ]);
    await tester.pumpWidget(testApp(const AppointmentScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Future scan'), findsOneWidget);
    expect(find.text('Past'), findsOneWidget);
    expect(find.text('Old check-up'), findsOneWidget);
  });

  testWidgets('unreadable data turns off changes', (tester) async {
    SharedPreferences.setMockInitialValues({'appointments_v1': 'broken'});
    await tester.pumpWidget(testApp(const AppointmentScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('could not be read'), findsOneWidget);
    expect(find.text('Add'), findsNothing);
  });
}

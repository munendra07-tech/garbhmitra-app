import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garbhmitra/data/pregnancy_date_store.dart';
import 'package:garbhmitra/screens/timeline_screen.dart';

import 'test_app.dart';

String _ymd(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

void main() {
  testWidgets('a saved date opens straight on the current week', (
    tester,
  ) async {
    final lmp = DateTime.now().subtract(const Duration(days: 70));
    SharedPreferences.setMockInitialValues({
      'pregnancy_date_kind_v1': 'lmp',
      'pregnancy_date_v1': _ymd(lmp),
    });
    await tester.pumpWidget(testApp(const TimelineScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('about 10 weeks and 0 days'), findsOneWidget);
    expect(find.text('Remove saved date'), findsOneWidget);
  });

  testWidgets('nothing saved shows Choose date and no Remove button', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(testApp(const TimelineScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Choose date'), findsOneWidget);
    expect(find.text('Remove saved date'), findsNothing);
  });

  testWidgets('unreadable saved date shows a message', (tester) async {
    SharedPreferences.setMockInitialValues({
      'pregnancy_date_kind_v1': 'lmp',
      'pregnancy_date_v1': 'garbage',
    });
    await tester.pumpWidget(testApp(const TimelineScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('could not be read'), findsOneWidget);
  });

  testWidgets('Remove saved date clears it from the phone', (tester) async {
    final lmp = DateTime.now().subtract(const Duration(days: 70));
    SharedPreferences.setMockInitialValues({
      'pregnancy_date_kind_v1': 'lmp',
      'pregnancy_date_v1': _ymd(lmp),
    });
    await tester.pumpWidget(testApp(const TimelineScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Remove saved date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(find.text('Choose date'), findsOneWidget);
    expect((await PregnancyDateStore.load()).record, isNull);
  });
}

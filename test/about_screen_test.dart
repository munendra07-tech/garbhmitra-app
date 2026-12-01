import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garbhmitra/screens/about_screen.dart';

import 'test_app.dart';

void main() {
  testWidgets('explains the app, privacy and emergency number', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(testApp(const AboutScreen()));
    await tester.pumpAndSettle();
    expect(find.text('What it is not'), findsOneWidget);
    expect(find.textContaining('saved only on this phone'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('Call 112'), 100);
    expect(find.textContaining('Call 112'), findsOneWidget);
  });

  testWidgets('Open My data goes to the My data screen', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(testApp(const AboutScreen()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Open My data'), 100);
    await tester.ensureVisible(find.text('Open My data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open My data'));
    await tester.pumpAndSettle();
    expect(find.text('My data'), findsOneWidget);
    // The My data list is long, so scroll down to the backup section.
    await tester.scrollUntilVisible(
      find.text('Keep a copy of your data'),
      200,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 200,
    );
    expect(find.text('Keep a copy of your data'), findsOneWidget);
  });
}

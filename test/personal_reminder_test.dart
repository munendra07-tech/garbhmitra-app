import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garbhmitra/data/personal_reminder.dart';
import 'package:garbhmitra/logic/my_data.dart';
import 'package:garbhmitra/screens/personal_reminders_screen.dart';

import 'test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('model', () {
    test('water reminder with a valid time is valid', () {
      const r = PersonalReminder(
        id: 1,
        kind: PersonalReminderKind.water,
        hour: 11,
        minute: 0,
      );
      expect(r.isValid, isTrue);
    });

    test('custom reminder needs its own words', () {
      const r = PersonalReminder(
        id: 1,
        kind: PersonalReminderKind.custom,
        label: '  ',
        hour: 11,
        minute: 0,
      );
      expect(r.isValid, isFalse);
    });

    test('walk reminder saves and loads back as a walk', () {
      const r = PersonalReminder(
        id: 4,
        kind: PersonalReminderKind.walk,
        hour: 18,
        minute: 0,
      );
      expect(r.isValid, isTrue);
      final back = PersonalReminder.fromJson(r.toJson());
      expect(back.kind, PersonalReminderKind.walk);
    });

    test('older saved kinds still load by name', () {
      for (final name in ['water', 'restBreak']) {
        final r = PersonalReminder.fromJson({
          'id': 1,
          'kind': name,
          'hour': 9,
          'minute': 0,
        });
        expect(r.kind.name, name);
      }
    });

    test('impossible time is invalid', () {
      const r = PersonalReminder(
        id: 1,
        kind: PersonalReminderKind.restBreak,
        hour: 25,
        minute: 0,
      );
      expect(r.isValid, isFalse);
    });

    test('saves and loads back exactly', () {
      const r = PersonalReminder(
        id: 7,
        kind: PersonalReminderKind.custom,
        label: 'Stretch my legs',
        hour: 15,
        minute: 30,
        enabled: false,
      );
      final b = PersonalReminder.fromJson(r.toJson());
      expect(b.kind, PersonalReminderKind.custom);
      expect(b.label, 'Stretch my legs');
      expect(b.hour, 15);
      expect(b.minute, 30);
      expect(b.enabled, isFalse);
    });

    test('unknown kind loads as invalid, not as something else', () {
      final json = const PersonalReminder(
        id: 1,
        kind: PersonalReminderKind.water,
        hour: 9,
        minute: 0,
      ).toJson()..['kind'] = 'mystery';
      expect(PersonalReminder.fromJson(json).isValid, isFalse);
    });

    test('own words are trimmed and shortened', () {
      expect(PersonalReminder.cleanLabel('  a   b  '), 'a b');
      expect(
        PersonalReminder.cleanLabel('x' * 100).length,
        PersonalReminder.maxLabelLength,
      );
    });
  });

  group('store', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('nothing saved gives empty and no problem', () async {
      final r = await PersonalReminderStore.load();
      expect(r.entries, isEmpty);
      expect(r.hadProblem, isFalse);
    });

    test('corrupt data is reported and not overwritten', () async {
      SharedPreferences.setMockInitialValues({'personal_reminders_v1': 'x'});
      final r = await PersonalReminderStore.load();
      expect(r.hadProblem, isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('personal_reminders_v1'), 'x');
    });

    test('My data counts daily reminders', () async {
      await PersonalReminderStore.save(const [
        PersonalReminder(
          id: 1,
          kind: PersonalReminderKind.water,
          hour: 11,
          minute: 0,
        ),
      ]);
      final s = await MyData.load();
      expect(s.personalReminders, 1);
      expect(s.isEmpty, isFalse);
    });
  });

  group('screen', () {
    testWidgets('empty list shows hint, notice and Add button', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(testApp(const PersonalRemindersScreen()));
      await tester.pumpAndSettle();
      expect(find.textContaining('No daily reminders yet'), findsOneWidget);
      expect(find.textContaining('limit fluids or activity'), findsOneWidget);
      expect(find.text('Add reminder'), findsOneWidget);
    });

    testWidgets('saved reminders are listed by time', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await PersonalReminderStore.save(const [
        PersonalReminder(
          id: 2,
          kind: PersonalReminderKind.restBreak,
          hour: 15,
          minute: 0,
        ),
        PersonalReminder(
          id: 1,
          kind: PersonalReminderKind.water,
          hour: 9,
          minute: 30,
        ),
      ]);
      await tester.pumpWidget(testApp(const PersonalRemindersScreen()));
      await tester.pumpAndSettle();
      final water = tester.getTopLeft(find.text('Drink water'));
      final rest = tester.getTopLeft(find.text('Take a short break'));
      expect(water.dy, lessThan(rest.dy));
      expect(find.text('9:30 AM'), findsOneWidget);
    });

    testWidgets('unreadable data turns off changes', (tester) async {
      SharedPreferences.setMockInitialValues({
        'personal_reminders_v1': 'broken',
      });
      await tester.pumpWidget(testApp(const PersonalRemindersScreen()));
      await tester.pumpAndSettle();
      expect(find.textContaining('could not be read'), findsOneWidget);
      expect(find.text('Add reminder'), findsNothing);
    });

    // Regression: the own-words dialog used to crash while closing because
    // its text box was freed too early.
    testWidgets('own-words dialog closes without an error', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(testApp(const PersonalRemindersScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add reminder'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Something else (your own words)'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Stretch my legs');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // The time picker opens next; cancelling it saves nothing.
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect((await PersonalReminderStore.load()).entries, isEmpty);
    });
  });
}

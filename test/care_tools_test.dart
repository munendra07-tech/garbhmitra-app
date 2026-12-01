import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/app_info.dart';
import 'package:garbhmitra/data/appointment.dart';
import 'package:garbhmitra/data/contraction.dart';
import 'package:garbhmitra/data/doctor_question.dart';
import 'package:garbhmitra/data/medication_entry.dart';
import 'package:garbhmitra/data/pregnancy_date_store.dart';
import 'package:garbhmitra/data/reading.dart';
import 'package:garbhmitra/data/reminder_entry.dart';
import 'package:garbhmitra/l10n/app_localizations.dart';
import 'package:garbhmitra/logic/doctor_summary.dart';
import 'package:garbhmitra/logic/reading_text.dart';
import 'package:garbhmitra/screens/contraction_screen.dart';
import 'package:garbhmitra/screens/readings_screen.dart';
import 'package:garbhmitra/widgets/report_problem_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'flutter_test_config.dart' show shared;
import 'test_app.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _now = DateTime(2026, 11, 11, 10);

Reading _bp(int s, int d, {String note = ''}) => Reading(
  id: 'r$s$d',
  kind: ReadingKind.bloodPressure,
  takenAt: _now,
  systolic: s,
  diastolic: d,
  note: note,
);

/// Words that would judge a reading. None may ever appear in what the app
/// shows about a reading.
final _judging = RegExp(
  r'\b(normal|high|low|good|bad|danger|safe)\b',
  caseSensitive: false,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('readings', () {
    test('typing mistakes are caught; real numbers are saved as typed', () {
      expect(Reading.check(_bp(120, 80)), isNull);
      expect(Reading.check(_bp(1200, 80)), ReadingProblem.checkNumber);
      expect(Reading.check(_bp(80, 120)), ReadingProblem.checkNumber);
      expect(
        Reading.check(
          Reading(
            id: 'x',
            kind: ReadingKind.bloodSugar,
            takenAt: _now,
            sugar: 95,
          ),
        ),
        ReadingProblem.missing,
        reason: 'when it was taken is needed',
      );
      expect(ReadingText.parse('62,5'), 62.5);
      expect(ReadingText.number(62.0), '62');
    });

    test('a reading is shown with its unit and never judged', () {
      for (final r in [
        _bp(170, 110),
        _bp(90, 60),
        Reading(
          id: 's',
          kind: ReadingKind.bloodSugar,
          takenAt: _now,
          sugar: 250,
          sugarTiming: SugarTiming.afterMeal,
        ),
        Reading(
          id: 'w',
          kind: ReadingKind.weight,
          takenAt: _now,
          weightKg: 61.5,
        ),
      ]) {
        final text = ReadingText.value(_en, r);
        expect(text, isNot(matches(_judging)), reason: text);
      }
      expect(ReadingText.value(_en, _bp(120, 80)), '120/80 mmHg');
    });

    test('saved readings come back newest first; damage is reported', () async {
      await ReadingStore.save([
        _bp(110, 70),
        Reading(
          id: 'n',
          kind: ReadingKind.weight,
          takenAt: _now.add(const Duration(days: 1)),
          weightKg: 60,
        ),
      ]);
      final r = await ReadingStore.load();
      expect(r.hadProblem, isFalse);
      expect(r.entries.first.kind, ReadingKind.weight);

      SharedPreferences.setMockInitialValues({'readings_v1': 'not json'});
      expect((await ReadingStore.load()).hadProblem, isTrue);
    });

    testWidgets('add a blood pressure reading from the form', (tester) async {
      usePhoneSize(tester);
      await tester.pumpWidget(testApp(const ReadingsScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add a reading'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Upper number (systolic)'),
        '118',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Lower number (diastolic)'),
        '76',
      );
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.textContaining('118/76 mmHg'), findsOneWidget);
      expect((await ReadingStore.load()).entries.single.systolic, 118);
    });
  });

  group('contraction timer', () {
    test('shared text lists times, lengths and gaps only', () {
      final start = DateTime(2026, 11, 11, 3, 0);
      final list = [
        Contraction(start, start.add(const Duration(seconds: 45))),
        Contraction(
          start.add(const Duration(minutes: 6)),
          start.add(const Duration(minutes: 7, seconds: 5)),
        ),
      ];
      final text = ContractionScreen.shareText(
        _en,
        list,
        (d) => '${d.hour}:${d.minute.toString().padLeft(2, '0')}',
      );
      expect(text, contains('3:00: lasted 0 min 45 s'));
      expect(
        text,
        contains('3:06: lasted 1 min 05 s, 6 min 00 s after the one before'),
      );
      expect(text.toLowerCase(), isNot(contains('hospital')));
    });

    testWidgets('start and end a contraction; it is saved', (tester) async {
      usePhoneSize(tester);
      await tester.pumpWidget(testApp(const ContractionScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tap when it starts'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Tap when it ends'), findsOneWidget);
      await tester.tap(find.text('Tap when it ends'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final saved = await ContractionStore.load();
      expect(saved.entries.single.end, isNotNull);
      expect(find.text('Share the times'), findsOneWidget);
    });
  });

  group('summary for my doctor', () {
    final med = MedicationEntry(
      id: 'm1',
      name: 'Folic acid',
      instructions: '1 tablet after breakfast',
      reason: 'Told by doctor',
      prescribedBy: 'Dr Sample',
      createdAt: _now,
    );

    String build({
      DoctorSummaryOptions options = const DoctorSummaryOptions(),
      List<Appointment> appointments = const [],
    }) {
      return DoctorSummary.build(
        t: _en,
        options: options,
        now: _now,
        formatDate: (d) => '${d.day}/${d.month}',
        formatDateTime: (d) => '${d.day}/${d.month} ${d.hour}h',
        formatTime: (h, m) => '$h:$m',
        date: PregnancyDateRecord(DateKind.lmp, DateTime(2026, 9, 1)),
        appointments: appointments,
        medicines: [med],
        reminders: const [
          ReminderEntry(id: 1, medicationId: 'm1', hour: 9, minute: 0),
        ],
        questions: [
          DoctorQuestion(
            id: 'q1',
            text: 'Is my sleep enough?',
            createdAt: _now,
          ),
          DoctorQuestion(
            id: 'q2',
            text: 'Already asked one',
            createdAt: _now,
            asked: true,
          ),
        ],
        readings: [_bp(150, 95, note: 'evening')],
      );
    }

    test('only her own entries, exactly as typed, and not a record', () {
      final text = build(
        appointments: [
          Appointment(
            id: 'a1',
            title: 'PHC check-up',
            when: _now.add(const Duration(days: 2)),
            notes: 'private note',
            notificationId: 1,
          ),
          Appointment(
            id: 'a0',
            title: 'Old visit',
            when: _now.subtract(const Duration(days: 2)),
            notificationId: 2,
          ),
        ],
      );
      expect(text, contains('not a medical record'));
      expect(text, contains('- Folic acid: 1 tablet after breakfast'));
      expect(text, contains('Reason I was told: Told by doctor'));
      expect(text, contains('My reminder times: 9:0'));
      expect(text, contains('Is my sleep enough?'));
      expect(text, isNot(contains('Already asked one')));
      expect(text, contains('PHC check-up'));
      expect(text, isNot(contains('Old visit')));
      expect(text, isNot(contains('private note')));
      expect(text, contains('150/95 mmHg (evening)'));
      expect(text, isNot(matches(_judging)));
    });

    test('switched-off parts are left out', () {
      final text = build(
        options: const DoctorSummaryOptions(
          dates: false,
          appointments: false,
          medicines: false,
          questions: false,
          readings: false,
        ),
      );
      expect(text, isNot(contains('Folic acid')));
      expect(text, contains('Nothing chosen to include.'));
    });
  });

  group('report a problem', () {
    test(
      'the message holds only the page, language, version and her words',
      () {
        final text = ReportProblemButton.message(
          t: _en,
          page: 'Warning Signs',
          language: 'te',
          problem: 'Hard to understand',
          details: 'Line two is unclear',
        );
        expect(text, contains('Please send to: garbhmitra.feedback@gmail.com'));
        expect(text, contains('Page: Warning Signs'));
        expect(text, contains('Language: te'));
        expect(text, contains('App version: ${AppInfo.version}'));
        expect(text, contains('Details: Line two is unclear'));
        expect(text.split('\n').length, lessThanOrEqualTo(7));
      },
    );

    test('the app version matches pubspec.yaml', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('version: ${AppInfo.version}+'));
    });

    for (final code in ['en', 'te', 'hi']) {
      testWidgets('[$code] report dialog fits at 2x and shares', (
        tester,
      ) async {
        usePhoneSize(tester);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        shared.clear();
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(code),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: ReportProblemButton(page: 'Food')),
          ),
        );
        final t = lookupAppLocalizations(Locale(code));
        await tester.tap(find.text(t.reportButton));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text(t.reportSend));
        await tester.pumpAndSettle();
        expect(shared.single, contains(t.reportMessagePage('Food')));
      });
    }
  });
}

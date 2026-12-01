import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garbhmitra/data/anganwadi_content.dart';
import 'package:garbhmitra/data/anganwadi_ration_store.dart';
import 'package:garbhmitra/data/appointment.dart';
import 'package:garbhmitra/data/appointment_store.dart';
import 'package:garbhmitra/data/doctor_question.dart';
import 'package:garbhmitra/data/medication_entry.dart';
import 'package:garbhmitra/data/medication_store.dart';
import 'package:garbhmitra/data/personal_reminder.dart';
import 'package:garbhmitra/data/reminder_entry.dart';
import 'package:garbhmitra/data/reminder_store.dart';
import 'package:garbhmitra/data/work_mode.dart';
import 'package:garbhmitra/data/app_language.dart';
import 'package:garbhmitra/l10n/app_localizations.dart';
import 'package:garbhmitra/main.dart';

import 'test_app.dart';

/// Accessibility check (instructions Stage 5): every section must open and
/// lay out without overflow on a common phone when the user has made the
/// phone's text larger.
/// Every section on the home screen, in [code]'s words.
List<String> _sections(String code) {
  final t = lookupAppLocalizations(Locale(code));
  return [
    t.homeTileTimeline,
    t.homeTileAppointments,
    t.kitchenDalChawal,
    t.homeTileQuestions,
    t.homeTilePersonal,
    t.homeTileReadings,
    t.homeTileDoctorSummary,
    t.homeTileMedication,
    t.homeWorkMode,
    t.homeTileAnganwadi,
    t.homeReadyEmergency,
    t.homeReadyPlan,
    t.homeReadyContractions,
    t.homeReadyBag,
    t.homeReadyMcp,
    t.homeReadyFamily,
    t.homeTileLearn,
    t.homeTileWarnings,
    t.homeTileMyData,
    t.homeTileAbout,
  ];
}

/// Each form or dialog: (section, button that opens it, what it is).
List<(String, String, String)> _forms(String code) {
  final t = lookupAppLocalizations(Locale(code));
  return [
    (t.homeTileAppointments, t.commonAdd, 'add appointment form'),
    (t.homeTileMedication, t.medAddMedicine, 'add medicine form'),
    (t.homeTilePersonal, t.personalAdd, 'reminder type dialog'),
    (t.homeTileQuestions, t.questionsAdd, 'question dialog'),
    (t.homeTileMyData, t.myDataDeleteButton, 'delete confirmation'),
    (t.homeReadyPlan, t.planAddContact, 'add number dialog'),
    (t.homeWorkMode, t.workAdd, 'work reminder dialog'),
    (t.homeTileAnganwadi, t.rationContactAdd, 'add Anganwadi worker dialog'),
    (t.homeReadyBag, t.bagAdd, 'add bag item dialog'),
    (t.homeTileReadings, t.readingsAdd, 'add reading form'),
  ];
}

Future<void> _fillSampleData() async {
  final now = DateTime.now();
  SharedPreferences.setMockInitialValues({
    'pregnancy_date_kind_v1': 'lmp',
    'pregnancy_date_v1':
        '${now.year}-${now.month.toString().padLeft(2, '0')}-01',
    'food_at_home_v1': ['Rice', 'Toor dal'],
  });
  await MedicationStore.save([
    MedicationEntry(
      id: 'm1',
      name: 'Sample medicine with a fairly long name',
      instructions: 'As written on the prescription, which may be long',
      reason: 'Told by doctor',
      prescribedBy: 'Dr Sample',
      createdAt: now,
    ),
  ]);
  await ReminderStore.save([
    const ReminderEntry(id: 5, medicationId: 'm1', hour: 8, minute: 30),
  ]);
  await AppointmentStore.save([
    Appointment(
      id: 'a1',
      title: 'Check-up at the primary health centre',
      when: now.add(const Duration(days: 3)),
      place: 'Village PHC, near the bus stand',
      reminder: AppointmentReminder.dayBefore,
      notificationId: 9,
    ),
  ]);
  await PersonalReminderStore.save(const [
    PersonalReminder(
      id: 3,
      kind: PersonalReminderKind.custom,
      label: 'Stretch my legs and walk a little',
      hour: 15,
      minute: 0,
    ),
  ]);
  await RationStore.saveState(AnganwadiState.andhraPradesh);
  await WorkModeStore.save(
    const WorkMode(
      days: {1, 2, 3, 4, 5},
      reminders: [
        WorkReminder(
          slot: 1,
          kind: PersonalReminderKind.water,
          hour: 11,
          minute: 0,
        ),
      ],
    ),
  );
  await DoctorQuestionStore.save([
    DoctorQuestion(
      id: 'q1',
      text: 'Is it normal to feel tired in the afternoon?',
      createdAt: now,
    ),
  ]);
}

/// Opens [section] from home, taps [button] and checks the form or dialog
/// that opens lays out without overflow.
Future<void> _checkOpens(
  WidgetTester tester,
  String section,
  String button,
  String what,
) async {
  await openSection(tester, section);
  // The button may be further down the section's own list.
  await tester.scrollUntilVisible(
    find.text(button),
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.ensureVisible(find.text(button));
  await tester.pumpAndSettle();
  await tester.tap(find.text(button));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull, reason: what);
}

void main() {
  tearDown(() => AppLanguages.current.value = AppLanguages.defaultLocale);

  // English, Telugu and Hindi: Telugu words are often much longer, so every
  // screen is checked in every language.
  for (final code in ['en', 'te', 'hi']) {
    for (final scale in [1.3, 2.0]) {
      testWidgets('[$code] forms and dialogs fit with text size x$scale', (
        tester,
      ) async {
        usePhoneSize(tester);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        AppLanguages.current.value = Locale(code);
        await _fillSampleData();
        for (final (section, button, what) in _forms(code)) {
          // Start each case from a fresh app so dialogs never stack up.
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(const GarbhMitraApp());
          await tester.pumpAndSettle();
          await _checkOpens(tester, section, button, '[$code] $what');
        }
      });

      testWidgets('[$code] all sections fit with text size x$scale', (
        tester,
      ) async {
        usePhoneSize(tester);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        AppLanguages.current.value = Locale(code);
        await _fillSampleData();

        await tester.pumpWidget(const GarbhMitraApp());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '[$code] home');

        for (final title in _sections(code)) {
          await openSection(tester, title);
          expect(tester.takeException(), isNull, reason: '[$code] $title');
          expect(
            find.byType(BackButton),
            findsOneWidget,
            reason: '[$code] Tapping "$title" did not open it',
          );
          // pageBack() only finds an English "Back" tooltip.
          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();
        }
      });
    }
  }
}

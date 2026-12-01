import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/birth_plan.dart';
import 'package:garbhmitra/data/personal_reminder.dart';
import 'package:garbhmitra/data/work_mode.dart';
import 'package:garbhmitra/l10n/app_localizations_en.dart';
import 'package:garbhmitra/logic/backup.dart';
import 'package:garbhmitra/logic/emergency_card_text.dart';
import 'package:garbhmitra/logic/my_data.dart';
import 'package:garbhmitra/logic/read_aloud.dart';
import 'package:garbhmitra/logic/reminder_schedule.dart';
import 'package:garbhmitra/logic/work_scheduling.dart';
import 'package:garbhmitra/screens/emergency_card_screen.dart';
import 'package:garbhmitra/screens/warning_screen.dart';
import 'package:garbhmitra/screens/work_mode_screen.dart';
import 'package:garbhmitra/widgets/listen_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'flutter_test_config.dart';
import 'test_app.dart';

/// Records what would be spoken instead of using the phone's voice.
class FakeSpeech implements SpeechEngine {
  final List<String> spoken = [];
  @override
  Future<bool> speak(String text, String languageTag) async {
    spoken.add(text);
    return true;
  }

  @override
  Future<void> stop() async {}
}

class _NoVoice implements SpeechEngine {
  @override
  Future<bool> speak(String text, String languageTag) async => false;
  @override
  Future<void> stop() async {}
}

class _Set {
  final int id;
  final int weekday;
  final String body;
  _Set(this.id, this.weekday, this.body);
}

void main() {
  final t = AppLocalizationsEn();

  group('weekday schedule', () {
    test('finds the next time on a weekday, strictly after now', () {
      // Wednesday 11 Nov 2026, 10:00.
      final now = DateTime(2026, 11, 11, 10, 0);
      expect(now.weekday, DateTime.wednesday);
      expect(
        ReminderSchedule.nextWeekdayOccurrence(now, 3, 11, 0),
        DateTime(2026, 11, 11, 11, 0),
      );
      expect(
        ReminderSchedule.nextWeekdayOccurrence(now, 3, 9, 0),
        DateTime(2026, 11, 18, 9, 0),
      );
      expect(
        ReminderSchedule.nextWeekdayOccurrence(now, 5, 9, 0),
        DateTime(2026, 11, 13, 9, 0),
      );
      expect(
        ReminderSchedule.nextWeekdayOccurrence(now, 1, 9, 0),
        DateTime(2026, 11, 16, 9, 0),
      );
      expect(
        ReminderSchedule.nextWeekdayOccurrence(
          DateTime(2026, 11, 30, 20),
          1,
          8,
          0,
        ),
        DateTime(2026, 12, 7, 8, 0),
      );
    });

    test('nextOnDays picks the soonest and handles no days', () {
      final now = DateTime(2026, 11, 11, 10, 0);
      expect(
        ReminderSchedule.nextOnDays(now, {1, 5}, 9, 0),
        DateTime(2026, 11, 13, 9, 0),
      );
      expect(ReminderSchedule.nextOnDays(now, {}, 9, 0), isNull);
    });

    test('each reminder and weekday has its own notification id', () {
      final ids = <int>{};
      for (var s = 1; s <= WorkReminder.maxSlot; s++) {
        for (var d = 1; d <= 7; d++) {
          ids.add(WorkReminder.notificationId(s, d));
        }
      }
      expect(ids.length, WorkReminder.maxSlot * 7);
      expect(ids.every((i) => i > 0 && i < 2147483647), isTrue);
    });
  });

  group('work mode data', () {
    test('saves and loads back', () async {
      SharedPreferences.setMockInitialValues({});
      await WorkModeStore.save(
        const WorkMode(
          days: {1, 3, 5},
          reminders: [
            WorkReminder(
              slot: 2,
              kind: PersonalReminderKind.walk,
              hour: 14,
              minute: 30,
              enabled: false,
            ),
          ],
        ),
      );
      final r = await WorkModeStore.load();
      expect(r.hadProblem, isFalse);
      expect(r.mode.days, {1, 3, 5});
      expect(r.mode.reminders.single.kind, PersonalReminderKind.walk);
      expect(r.mode.reminders.single.enabled, isFalse);
    });

    test('nothing saved is not a problem; damaged data is reported', () async {
      SharedPreferences.setMockInitialValues({});
      expect((await WorkModeStore.load()).hadProblem, isFalse);
      SharedPreferences.setMockInitialValues({'work_mode_v1': 'not json'});
      expect((await WorkModeStore.load()).hadProblem, isTrue);
      SharedPreferences.setMockInitialValues({
        'work_mode_v1':
            '{"days":[1,9],"reminders":[{"slot":1,"kind":"custom","hour":1,"minute":1}]}',
      });
      final r = await WorkModeStore.load();
      expect(r.hadProblem, isTrue);
      expect(r.mode.days, {1});
      expect(r.mode.reminders, isEmpty);
    });

    test('restoring a backup switches work reminders off', () async {
      SharedPreferences.setMockInitialValues({});
      await WorkModeStore.save(
        const WorkMode(
          days: {1},
          reminders: [
            WorkReminder(
              slot: 1,
              kind: PersonalReminderKind.water,
              hour: 9,
              minute: 0,
            ),
          ],
        ),
      );
      final values = <String, Object>{
        'work_mode_v1': (await SharedPreferences.getInstance()).getString(
          'work_mode_v1',
        )!,
      };
      await Backup.restore(values, cancelNotifications: () async {});
      final r = await WorkModeStore.load();
      expect(r.mode.days, {1});
      expect(r.mode.reminders.single.enabled, isFalse);
    });

    test('My data counts working days and lists unreadable data', () async {
      SharedPreferences.setMockInitialValues({});
      expect((await MyData.load()).workReminders, 0);
      await WorkModeStore.save(const WorkMode(days: {2}));
      final s = await MyData.load();
      expect(s.workReminders, 1);
      expect(s.isEmpty, isFalse);
      SharedPreferences.setMockInitialValues({'work_mode_v1': '[1'});
      expect((await MyData.load()).unreadable, contains(MyDataSection.workMode));
    });
  });

  group('working days screen', () {
    final sets = <_Set>[];
    final cancelled = <int>[];

    setUp(() {
      sets.clear();
      cancelled.clear();
      WorkScheduling.requestPermission = () async => true;
      WorkScheduling.scheduleWeekly =
          ({
            required id,
            required title,
            required body,
            required weekday,
            required hour,
            required minute,
          }) async {
            sets.add(_Set(id, weekday, body));
            return true;
          };
      WorkScheduling.cancel = (id) async => cancelled.add(id);
    });

    testWidgets('adding a reminder sets it on every chosen day only', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await WorkModeStore.save(const WorkMode(days: {1, 3}));
      await tester.pumpWidget(testApp(const WorkModeScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text(t.workAdd));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.personalKindWater));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(sets.map((s) => s.weekday).toSet(), {1, 3});
      expect(sets.length, 2);
      // Fixed, advice-free wording.
      expect(sets.every((s) => s.body == t.personalBodyWater), isTrue);
      final saved = (await WorkModeStore.load()).mode;
      expect(saved.reminders.single.kind, PersonalReminderKind.water);
      expect(saved.reminders.single.enabled, isTrue);
    });

    testWidgets('no working day chosen: asks for one, sets nothing', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(testApp(const WorkModeScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.workAdd));
      await tester.pumpAndSettle();
      expect(find.text(t.workNoDays), findsOneWidget);
      expect(sets, isEmpty);
    });

    testWidgets('changing days moves the reminders to the new days', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await WorkModeStore.save(
        const WorkMode(
          days: {1},
          reminders: [
            WorkReminder(
              slot: 1,
              kind: PersonalReminderKind.restBreak,
              hour: 10,
              minute: 0,
            ),
          ],
        ),
      );
      await tester.pumpWidget(testApp(const WorkModeScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilterChip, 'Tue'));
      await tester.pumpAndSettle();
      expect(sets.map((s) => s.weekday).toSet(), {1, 2});
      expect((await WorkModeStore.load()).mode.days, {1, 2});

      // The last day cannot be removed while a reminder is on.
      await tester.tap(find.widgetWithText(FilterChip, 'Tue'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Mon'));
      await tester.pumpAndSettle();
      expect(find.text(t.workNoDays), findsOneWidget);
      expect((await WorkModeStore.load()).mode.days, {1});
    });

    testWidgets('switching off and deleting cancel all seven weekdays', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await WorkModeStore.save(
        const WorkMode(
          days: {1, 2},
          reminders: [
            WorkReminder(
              slot: 4,
              kind: PersonalReminderKind.walk,
              hour: 16,
              minute: 0,
            ),
          ],
        ),
      );
      await tester.pumpWidget(testApp(const WorkModeScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(
        (await WorkModeStore.load()).mode.reminders.single.enabled,
        isFalse,
      );
      expect(cancelled.toSet(), {
        for (var d = 1; d <= 7; d++) WorkReminder.notificationId(4, d),
      });

      cancelled.clear();
      await tester.tap(find.byTooltip(t.commonDelete));
      await tester.pumpAndSettle();
      expect((await WorkModeStore.load()).mode.reminders, isEmpty);
      expect(cancelled.length, 7);
    });

    testWidgets('shows the pregnancy week and gives no workplace-law claims', (
      tester,
    ) async {
      usePhoneSize(tester);
      final lmp = DateTime.now().subtract(const Duration(days: 70));
      SharedPreferences.setMockInitialValues({
        'pregnancy_date_kind_v1': 'lmp',
        'pregnancy_date_v1':
            '${lmp.year}-${lmp.month.toString().padLeft(2, '0')}-${lmp.day.toString().padLeft(2, '0')}',
      });
      await tester.pumpWidget(testApp(const WorkModeScreen()));
      await tester.pumpAndSettle();
      expect(find.textContaining('Week 10'), findsOneWidget);
      expect(find.textContaining('HR'), findsOneWidget);
      final notice = t.workNotice.toLowerCase();
      for (final word in ['leave', 'law', 'legal', 'entitled', 'right']) {
        expect(notice.contains(word), isFalse, reason: word);
      }
    });
  });

  group('emergency card', () {
    testWidgets('empty: invites her to add details, no share button', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(testApp(const EmergencyCardScreen()));
      await tester.pumpAndSettle();
      expect(find.text(t.emergencyCardEmpty), findsOneWidget);
      expect(find.text(t.emergencyCardAdd), findsOneWidget);
      expect(find.text(t.emergencyCardShare), findsNothing);
      expect(find.textContaining('112'), findsWidgets);
    });

    testWidgets('shows only what she saved; call and share work', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await BirthPlanStore.savePlan(
        const BirthPlan(
          hospital: 'Example Hospital',
          hospitalAddress: 'Example Road',
          transport: 'Neighbour with a car',
        ),
      );
      await BirthPlanStore.saveContacts(const [
        SavedContact(
          id: '1',
          role: ContactRole.ambulance,
          name: 'Example ambulance',
          phone: '0000 000 000',
        ),
        SavedContact(
          id: '2',
          role: ContactRole.bloodDonor,
          name: 'Example donor',
          phone: '1111 111 111',
        ),
      ]);
      dialled.clear();
      shared.clear();
      await tester.pumpWidget(testApp(const EmergencyCardScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Example Hospital'), findsOneWidget);
      expect(find.text('Neighbour with a car'), findsOneWidget);
      // Nothing she did not type (no companion line).
      expect(find.text(t.planCompanion), findsNothing);
      await tester.scrollUntilVisible(
        find.textContaining('Blood donor'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Ambulance'), findsOneWidget);
      expect(find.textContaining('Blood donor'), findsOneWidget);

      await tester.tap(find.textContaining('Example ambulance'));
      await tester.pumpAndSettle();
      expect(dialled, ['0000000000']);

      await tester.ensureVisible(find.text(t.emergencyCardShare));
      await tester.tap(find.text(t.emergencyCardShare));
      await tester.pumpAndSettle();
      expect(shared, hasLength(1));
      expect(shared.single, startsWith(t.emergencyCardTitle));
      expect(shared.single, contains('112'));
      expect(shared.single, contains('Example Hospital'));
      expect(
        shared.single,
        contains('Example donor (Blood donor): 1111 111 111'),
      );
    });

    test('share text leaves out empty fields', () {
      final text = EmergencyCardText.shareText(
        t,
        const BirthPlan(hospital: 'H'),
        const [],
      );
      expect(text, contains('H'));
      expect(text.contains(t.planTransport), isFalse);
      expect(text.contains(t.emergencyCardNumbers), isFalse);
    });

    test('new roles are saved by name and old data still loads', () {
      final c = SavedContact.fromJson({
        'id': '1',
        'role': 'ambulance',
        'name': 'A',
        'phone': '108',
      });
      expect(c.role, ContactRole.ambulance);
      expect(c.toJson()['role'], 'ambulance');
      final old = SavedContact.fromJson({
        'id': '1',
        'role': 'asha',
        'name': 'A',
        'phone': '108',
      });
      expect(old.role, ContactRole.asha);
    });
  });

  group('listen button', () {
    late FakeSpeech speech;
    setUp(() {
      speech = FakeSpeech();
      ListenButton.engineFactory = () => speech;
    });
    tearDown(() => ListenButton.engineFactory = PhoneSpeechEngine.new);

    testWidgets('Warning signs reads the emergency number aloud', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(testApp(const WarningScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(t.readAloudStart));
      await tester.pumpAndSettle();
      expect(speech.spoken.join(' '), contains('112'));
    });

    testWidgets('Emergency card reads her own details aloud', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await BirthPlanStore.savePlan(
        const BirthPlan(hospital: 'Example Hospital'),
      );
      await tester.pumpWidget(testApp(const EmergencyCardScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(t.readAloudStart));
      await tester.pumpAndSettle();
      expect(speech.spoken.join(' '), contains('Example Hospital'));
    });

    testWidgets('a phone with no voice shows the usual message', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      ListenButton.engineFactory = _NoVoice.new;
      await tester.pumpWidget(testApp(const WarningScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(t.readAloudStart));
      await tester.pumpAndSettle();
      expect(find.text(t.readAloudUnavailable), findsOneWidget);
    });
  });
}

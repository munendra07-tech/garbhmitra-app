import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/anganwadi_content.dart';
import 'package:garbhmitra/data/anganwadi_ration_store.dart';
import 'package:garbhmitra/data/birth_plan.dart';
import 'package:garbhmitra/l10n/app_localizations_en.dart';
import 'package:garbhmitra/logic/my_data.dart';
import 'package:garbhmitra/screens/anganwadi_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'flutter_test_config.dart';
import 'test_app.dart';

void main() {
  final t = AppLocalizationsEn();

  Future<void> scrollTo(WidgetTester tester, Finder f) => tester
      .scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);

  group('content from the Andhra Pradesh order', () {
    test('lists 77 mandals in 8 districts, none empty or repeated', () {
      expect(AnganwadiContent.mandalCount, 77);
      expect(AnganwadiContent.mandalsByDistrict.length, 8);
      final all = [
        for (final e in AnganwadiContent.mandalsByDistrict.entries)
          for (final m in e.value) '${e.key}/$m',
      ];
      expect(all.toSet().length, 77);
      expect(all.every((x) => !x.endsWith('/')), isTrue);
      expect(
        AnganwadiContent.mandalsByDistrict['Srikakulam'],
        contains('Veeraghattam'),
      );
    });

    test('the food lines match the order (25 days, amounts, weekly items)', () {
      for (final x in ['125 g', '30 g', '16 g', '50 g', '25 days']) {
        expect(t.rationHot, contains(x));
      }
      expect(t.rationEgg, allOf(contains('1 egg'), contains('25 days')));
      expect(t.rationMilk, allOf(contains('200 ml'), contains('25 days')));
      expect(t.rationWeek1, contains('2 kg'));
      expect(t.rationWeek2, contains('500 g'));
      expect(t.rationWeek3, allOf(contains('500 g'), contains('jaggery')));
      expect(t.rationWeek4, contains('500 g'));
    });

    test('the Andhra Pradesh lines match the department page', () {
      expect(
        t.rationApMonthly,
        allOf(
          contains('3 kg'),
          contains('1 kg'),
          contains('500 ml'),
          contains('25 eggs'),
        ),
      );
      expect(t.rationApMilk, contains('5 litres'));
      for (final x in [
        'rice flakes 1 kg',
        'ragi flour 2 kg',
        'jaggery 250 g',
        'chikki 250 g',
        'dry dates 250 g',
      ]) {
        expect(t.rationApKitNon, contains(x));
      }
      for (final x in [
        'multigrain atta 2 kg',
        'ragi flour 1 kg',
        'jaggery 500 g',
        'chikki 500 g',
        'dry dates 500 g',
      ]) {
        expect(t.rationApKitTribal, contains(x));
      }
      expect(
        t.rationApWhen,
        allOf(contains('twice a month'), contains('25 days')),
      );
      // The older order is said to be unconfirmed.
      expect(t.rationOlderNote, contains('could not confirm'));
    });

    test('the Telangana lines match the official page', () {
      for (final x in ['150 g', '30 g', '16 g', '50 g', '25 days']) {
        expect(t.rationTsHot, contains(x));
      }
      expect(t.rationTsEgg, allOf(contains('1 egg'), contains('30 eggs')));
      expect(t.rationTsMilk, allOf(contains('200 ml'), contains('25 days')));
      expect(t.rationTsMilk, contains('curd'));
      expect(t.rationTsAtCentre, contains('not taken home'));
      expect(t.rationTsCoverage, contains('149'));
      // The page also names a medicine (iron-folic-acid tablets): the app
      // must not repeat it.
      final all = [
        t.rationTsSourceBody,
        t.rationTsHot,
        t.rationTsEgg,
        t.rationTsMilk,
        t.rationTsAtCentre,
        t.rationTsCoverage,
        t.rationTsEnrol,
      ].join(' ').toLowerCase();
      for (final w in ['iron', 'folic', 'tablet', 'ifa']) {
        expect(all.contains(w), isFalse, reason: w);
      }
    });

    test('wording never promises, decides or advises', () {
      final all = [
        t.rationApSourceBody,
        t.rationApMonthly,
        t.rationApMilk,
        t.rationApKitNon,
        t.rationApKitTribal,
        t.rationApWhen,
        t.rationOlderNote,
        t.rationTsSourceBody,
        t.rationTsHot,
        t.rationTsEgg,
        t.rationTsMilk,
        t.rationTsAtCentre,
        t.rationTsCoverage,
        t.rationTsEnrol,
        t.rationTsFindBody,
        t.rationNotice,
        t.rationSourceBody,
        t.rationHot,
        t.rationEgg,
        t.rationMilk,
        t.rationSameEveryMonth,
        t.rationMandalNote,
        t.rationFindBody,
      ].join(' ').toLowerCase();
      for (final w in [
        'entitled',
        'eligible',
        'guarantee',
        'you must',
        'you should',
        'safe',
      ]) {
        expect(all.contains(w), isFalse, reason: w);
      }
      expect(t.rationNotice, contains('Ask your Anganwadi worker'));
      expect(t.rationNotice, contains('not medical or nutrition advice'));
    });
  });

  group('her own record', () {
    test('saves, loads, and reports damaged data', () async {
      SharedPreferences.setMockInitialValues({});
      await RationStore.save({3, 1});
      expect((await RationStore.load()).months, {1, 3});
      SharedPreferences.setMockInitialValues({'anganwadi_ration_v1': 'x'});
      expect((await RationStore.load()).hadProblem, isTrue);
      SharedPreferences.setMockInitialValues({'anganwadi_ration_v1': '[2,12]'});
      final r = await RationStore.load();
      expect(r.hadProblem, isTrue);
      expect(r.months, {2});
    });

    test('My data counts ticks and lists unreadable data', () async {
      SharedPreferences.setMockInitialValues({});
      await RationStore.save({4});
      final s = await MyData.load();
      expect(s.rationMonths, 1);
      expect(s.isEmpty, isFalse);
      SharedPreferences.setMockInitialValues({'anganwadi_ration_v1': '[1'});
      expect(
        (await MyData.load()).unreadable,
        contains(MyDataSection.anganwadiRation),
      );
    });
  });

  group('screen', () {
    testWidgets('shows the notice, the chart and the ask-your-worker line', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({
        'anganwadi_state_v1': 'andhraPradesh',
      });
      await tester.pumpWidget(testApp(const AnganwadiScreen()));
      await tester.pumpAndSettle();
      expect(find.text(t.rationNotice), findsOneWidget);
      expect(find.text(t.rationApMonthly), findsOneWidget);
      // The older 2019 order is folded away until she opens it.
      expect(find.text(t.rationEgg), findsNothing);
      await scrollTo(tester, find.text(t.rationAskWorker));
      expect(find.text(t.rationAskWorker), findsOneWidget);
    });

    testWidgets('no state chosen: asks her to choose, shows no food list', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(testApp(const AnganwadiScreen()));
      await tester.pumpAndSettle();
      expect(find.text(t.rationChooseState), findsOneWidget);
      expect(find.text(t.rationEgg), findsNothing);
      expect(find.text(t.rationTsEgg), findsNothing);
    });

    testWidgets('choosing Telangana shows its page and remembers the choice', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(testApp(const AnganwadiScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.rationStateTs));
      await tester.pumpAndSettle();
      expect(find.text(t.rationTsEgg), findsOneWidget);
      await scrollTo(tester, find.text(t.rationTsAtCentre));
      expect(find.text(t.rationTsAtCentre), findsOneWidget);
      // Nothing from Andhra Pradesh: no take-home items, no mandal list.
      expect(find.text(t.rationWeek1), findsNothing);
      expect(find.text('Kurnool'), findsNothing);
      expect(await RationStore.loadState(), AnganwadiState.telangana);
      // Telangana has no official search link to show.
      await scrollTo(tester, find.text(t.rationTsFindBody));
      expect(find.text(t.rationFindLink), findsNothing);
    });

    testWidgets('switching state swaps the food list', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({
        'anganwadi_state_v1': 'telangana',
      });
      await tester.pumpWidget(testApp(const AnganwadiScreen()));
      await tester.pumpAndSettle();
      expect(find.text(t.rationTsEgg), findsOneWidget);
      await tester.tap(find.text(t.rationStateAp));
      await tester.pumpAndSettle();
      expect(find.text(t.rationApMonthly), findsOneWidget);
      expect(find.text(t.rationTsEgg), findsNothing);
    });

    testWidgets('a district opens to show its mandals', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({
        'anganwadi_state_v1': 'andhraPradesh',
      });
      await tester.pumpWidget(testApp(const AnganwadiScreen()));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text(t.rationOlderHeading));
      await tester.ensureVisible(find.text(t.rationOlderHeading));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.rationOlderHeading));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Kurnool'));
      await tester.ensureVisible(find.text('Kurnool'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kurnool'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Srisailam'), findsOneWidget);
    });

    testWidgets('adding her Anganwadi worker saves a number she can call', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      dialled.clear();
      await tester.pumpWidget(testApp(const AnganwadiScreen()));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text(t.rationContactAdd));
      await tester.tap(find.text(t.rationContactAdd));
      await tester.pumpAndSettle();
      // The type is already "Anganwadi worker".
      expect(find.text(t.roleAnganwadi), findsWidgets);
      await tester.enterText(
        find.widgetWithText(TextField, t.planContactName),
        'Example Worker',
      );
      await tester.enterText(
        find.widgetWithText(TextField, t.planContactPhone),
        '0000 000 000',
      );
      await tester.tap(find.text(t.commonSave));
      await tester.pumpAndSettle();
      final saved = (await BirthPlanStore.load()).contacts.single;
      expect(saved.role, ContactRole.anganwadi);
      await scrollTo(tester, find.textContaining('Example Worker'));
      await tester.tap(find.textContaining('Example Worker'));
      await tester.pumpAndSettle();
      expect(dialled, ['0000000000']);
    });

    testWidgets('the official search opens in the browser', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({
        'anganwadi_state_v1': 'andhraPradesh',
      });
      opened.clear();
      await tester.pumpWidget(testApp(const AnganwadiScreen()));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text(t.rationFindLink));
      await tester.tap(find.text(t.rationFindLink));
      await tester.pumpAndSettle();
      expect(opened, [AnganwadiContent.centreSearchUrl]);
    });

    testWidgets('ticking a month is remembered and can be cleared', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(testApp(const AnganwadiScreen()));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text(t.rationMonth(5)));
      await tester.ensureVisible(find.text(t.rationMonth(5)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.rationMonth(5)));
      await tester.pumpAndSettle();
      expect((await RationStore.load()).months, {5});
      await scrollTo(tester, find.text(t.rationClearTicks));
      await tester.ensureVisible(find.text(t.rationClearTicks));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.rationClearTicks));
      await tester.pumpAndSettle();
      expect((await RationStore.load()).months, isEmpty);
    });
  });
}

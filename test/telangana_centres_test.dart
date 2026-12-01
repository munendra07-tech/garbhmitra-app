import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/anganwadi_content.dart';
import 'package:garbhmitra/data/telangana_centres.dart';
import 'package:garbhmitra/l10n/app_localizations_en.dart';
import 'package:garbhmitra/screens/anganwadi_screen.dart';
import 'package:garbhmitra/widgets/telangana_centre_finder.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

const _tiny = '''
{"month":"2026-08","districts":{
 "Adilabad":{"Adilabad":{"Sector One":[["1","Alpha"],["2","Beta"]],"Sector Two":[["3","Gamma"]]}},
 "Nalgonda":{"Devarakonda":{"Chandampet":[["4","Delta"]]}}
}}
''';

Future<TelanganaCentres> _fake() async => TelanganaCentres.parse(_tiny);

void main() {
  final t = AppLocalizationsEn();

  group('the bundled list', () {
    late Map<String, dynamic> doc;
    setUpAll(() {
      doc = jsonDecode(
        File(TelanganaCentres.asset).readAsStringSync(),
      ) as Map<String, dynamic>;
    });

    test('has the whole State: 33 districts, 149 projects, 35,781 centres', () {
      final data = TelanganaCentres.parse(jsonEncode(doc));
      expect(data.districts.length, 33);
      expect(
        data.districts.fold<int>(0, (a, d) => a + data.projects(d).length),
        149,
      );
      expect(data.total, 35781);
      expect(data.month, '2026-08');
    });

    test('keeps names and codes only: no counts of women, no coordinates', () {
      final raw = File(TelanganaCentres.asset).readAsStringSync();
      for (final w in ['Tot_', 'lactating', 'pregnant', 'latitude', 'lat"']) {
        expect(raw.toLowerCase().contains(w.toLowerCase()), isFalse, reason: w);
      }
      expect(
        File(TelanganaCentres.asset).lengthSync(),
        lessThan(2 * 1024 * 1024),
      );
    });

    test('every centre has a code and a name, and no code repeats', () {
      final data = TelanganaCentres.parse(jsonEncode(doc));
      final ids = <String>{};
      for (final d in data.districts) {
        for (final p in data.projects(d)) {
          for (final s in data.sectors(d, p)) {
            final list = data.centres(d, p, s);
            expect(list, isNotEmpty, reason: '$d/$p/$s');
            for (final c in list) {
              expect(c.id.trim(), isNotEmpty);
              expect(c.name.trim(), isNotEmpty);
              expect(ids.add(c.id), isTrue, reason: 'repeated code ${c.id}');
            }
          }
        }
      }
    });
  });

  group('the finder', () {
    Future<void> pick(WidgetTester tester, String label, String item) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(item).last);
      await tester.pumpAndSettle();
    }

    testWidgets('district, project and sector show the centres there', (
      tester,
    ) async {
      usePhoneSize(tester);
      await tester.pumpWidget(
        testApp(Scaffold(body: TelanganaCentreFinder(loader: _fake))),
      );
      await tester.pumpAndSettle();
      expect(find.text(t.finderPickDistrict), findsOneWidget);
      expect(find.text('Alpha (code 1)'), findsNothing);

      await pick(tester, t.finderDistrict, 'Adilabad');
      expect(find.text(t.finderPickProject), findsOneWidget);
      await pick(tester, t.finderProject, 'Adilabad');
      expect(find.text(t.finderPickSector), findsOneWidget);
      await pick(tester, t.finderSector, 'Sector One');

      expect(find.text(t.finderCount(2)), findsOneWidget);
      expect(find.text(t.finderCentre('Alpha', '1')), findsOneWidget);
      expect(find.text(t.finderCentre('Beta', '2')), findsOneWidget);
      // Only this sector.
      expect(find.text(t.finderCentre('Gamma', '3')), findsNothing);
      // The source and its warning are always shown.
      expect(
        find.textContaining('Government Open Data License'),
        findsOneWidget,
      );
      expect(find.textContaining('out of date or incomplete'), findsOneWidget);
    });

    testWidgets('changing the district clears the project and sector', (
      tester,
    ) async {
      usePhoneSize(tester);
      await tester.pumpWidget(
        testApp(Scaffold(body: TelanganaCentreFinder(loader: _fake))),
      );
      await tester.pumpAndSettle();
      await pick(tester, t.finderDistrict, 'Adilabad');
      await pick(tester, t.finderProject, 'Adilabad');
      await pick(tester, t.finderSector, 'Sector One');
      await pick(tester, t.finderDistrict, 'Nalgonda');
      expect(find.text(t.finderPickProject), findsOneWidget);
      expect(find.text(t.finderCentre('Alpha', '1')), findsNothing);
    });

    testWidgets('a failed load says so', (tester) async {
      usePhoneSize(tester);
      await tester.pumpWidget(
        testApp(
          Scaffold(
            body: TelanganaCentreFinder(
              loader: () async => throw Exception('no file'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(t.finderLoadFailed), findsOneWidget);
    });

    testWidgets('fits at the largest text size', (tester) async {
      usePhoneSize(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        testApp(
          Scaffold(
            body: SingleChildScrollView(
              child: TelanganaCentreFinder(loader: _fake),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await pick(tester, t.finderDistrict, 'Adilabad');
      await pick(tester, t.finderProject, 'Adilabad');
      await pick(tester, t.finderSector, 'Sector One');
      expect(tester.takeException(), isNull);
    });
  });

  group('on the Anganwadi screen', () {
    testWidgets(
      'Telangana shows the finder with the real list; Andhra Pradesh does not',
      (tester) async {
        usePhoneSize(tester);
        // Real file reading needs real time: load (and cache) the list first.
        await tester.runAsync(() => TelanganaCentres.load());
        SharedPreferences.setMockInitialValues({
          'anganwadi_state_v1': 'telangana',
        });
        await tester.pumpWidget(testApp(const AnganwadiScreen()));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(t.finderDistrict),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(t.finderDistrict), findsOneWidget);

        SharedPreferences.setMockInitialValues({
          'anganwadi_state_v1': 'andhraPradesh',
        });
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(testApp(const AnganwadiScreen()));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(t.rationFindLink),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(t.finderDistrict), findsNothing);
        expect(AnganwadiContent.centreSearchUrl, isNotEmpty);
      },
    );
  });
}

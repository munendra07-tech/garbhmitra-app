import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/appointment.dart';
import 'package:garbhmitra/data/birth_plan.dart';
import 'package:garbhmitra/data/hospital_bag.dart';
import 'package:garbhmitra/data/mcp_photos.dart';
import 'package:garbhmitra/l10n/app_localizations_en.dart';
import 'package:garbhmitra/logic/family_summary.dart';
import 'package:garbhmitra/logic/my_data.dart';
import 'package:garbhmitra/logic/pregnancy_dates.dart';
import 'package:garbhmitra/screens/birth_plan_screen.dart';
import 'package:garbhmitra/screens/family_share_screen.dart';
import 'package:garbhmitra/screens/hospital_bag_screen.dart';
import 'package:garbhmitra/screens/mcp_card_screen.dart';
import 'package:garbhmitra/screens/warning_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'flutter_test_config.dart';
import 'test_app.dart';

void main() {
  final t = AppLocalizationsEn();

  group('saved numbers', () {
    test('phone numbers are cleaned and checked', () {
      expect(SavedContact.cleanPhone(' 98765 43210 '), '98765 43210');
      expect(SavedContact.cleanPhone('+91-98765-43210'), '+91-98765-43210');
      expect(SavedContact.cleanPhone('108'), '108');
      expect(SavedContact.cleanPhone('12'), isNull);
      expect(SavedContact.cleanPhone('call me'), isNull);
      expect(SavedContact.cleanPhone(''), isNull);
      const c = SavedContact(
        id: '1',
        role: ContactRole.asha,
        name: 'Sunita',
        phone: '+91 98765-43210',
      );
      expect(c.dialNumber, '+919876543210');
    });

    test('plan and numbers save and load back', () async {
      SharedPreferences.setMockInitialValues({});
      await BirthPlanStore.savePlan(
        const BirthPlan(hospital: 'District Hospital', transport: 'Auto'),
      );
      await BirthPlanStore.saveContacts(const [
        SavedContact(
          id: '1',
          role: ContactRole.hospital,
          name: 'DH',
          phone: '0123456',
        ),
      ]);
      final r = await BirthPlanStore.load();
      expect(r.hadProblem, isFalse);
      expect(r.plan.hospital, 'District Hospital');
      expect(r.contacts.single.role, ContactRole.hospital);
    });

    test('damaged saved numbers are reported, not hidden', () async {
      SharedPreferences.setMockInitialValues({'saved_contacts_v1': 'oops'});
      expect((await BirthPlanStore.load()).hadProblem, isTrue);
    });
  });

  group('family message', () {
    String build({
      FamilySummaryOptions options = const FamilySummaryOptions(),
      Appointment? appt,
    }) => FamilySummary.build(
      t: t,
      options: options,
      formatDate: (d) => '${d.day}/${d.month}/${d.year}',
      formatDateTime: (d) => '${d.day}/${d.month} ${d.hour}:00',
      roleName: (r) => r.name,
      emergencyNumber: '112',
      progress: PregnancyDates.fromLmp(
        DateTime(2026, 8, 1),
        DateTime(2026, 11, 10),
      ),
      nextAppointment: appt,
      plan: const BirthPlan(hospital: 'PHC Rampur'),
      contacts: const [
        SavedContact(
          id: '1',
          role: ContactRole.asha,
          name: 'Sunita',
          phone: '98765',
        ),
      ],
    );

    test('has week, due date as an estimate, plan, numbers and 112', () {
      final text = build();
      expect(text, contains('About 14 weeks pregnant'));
      expect(text, contains('an estimate'));
      expect(text, contains('Hospital: PHC Rampur'));
      expect(text, contains('asha: Sunita, 98765'));
      expect(text.split('\n').last, contains('call 112'));
    });

    test('never includes appointment notes', () {
      final text = build(
        appt: Appointment(
          id: 'a',
          title: 'Check-up',
          when: DateTime(2026, 12, 1, 10),
          place: 'PHC',
          notes: 'PRIVATE NOTE',
          notificationId: 4,
        ),
      );
      expect(text, contains('Check-up'));
      expect(text, isNot(contains('PRIVATE NOTE')));
    });

    test('switched-off parts are left out, 112 stays', () {
      final text = build(
        options: const FamilySummaryOptions(
          pregnancy: false,
          appointment: false,
          plan: false,
          contacts: false,
        ),
      );
      expect(text, isNot(contains('weeks')));
      expect(text, isNot(contains('Sunita')));
      expect(text, contains('call 112'));
    });
  });

  group('hospital bag', () {
    test('suggestion ids are unique and items are not empty', () {
      final ids = HospitalBagContent.suggestions.map((s) => s.id).toList();
      expect(ids.toSet().length, ids.length);
      expect(
        HospitalBagContent.suggestions.every((s) => s.text.trim().isNotEmpty),
        isTrue,
      );
    });

    test('ticks and own items save and load back', () async {
      SharedPreferences.setMockInitialValues({});
      await HospitalBagStore.save(
        const HospitalBag(
          ticked: {'money', 'not_a_real_id'},
          custom: [CustomBagItem(id: 'c1', text: 'Shawl', ticked: true)],
        ),
      );
      final r = await HospitalBagStore.load();
      expect(r.bag.ticked, {'money'});
      expect(r.bag.custom.single.text, 'Shawl');
      expect(r.bag.tickedCount, 2);
    });
  });

  group('MCP card photos', () {
    test('delete all my data removes the photos', () async {
      SharedPreferences.setMockInitialValues({});
      final src = File('${Directory.systemTemp.createTempSync().path}/card.jpg')
        ..writeAsBytesSync([1, 2, 3]);
      await McpPhotoStore.add(src.path);
      expect(await McpPhotoStore.list(), hasLength(1));
      expect((await MyData.load()).mcpPhotos, 1);
      await MyData.deleteAll(cancelNotifications: () async {});
      expect(await McpPhotoStore.list(), isEmpty);
    });

    testWidgets('a picked photo is saved and listed', (tester) async {
      usePhoneSize(tester);
      await tester.runAsync(McpPhotoStore.deleteAll);
      final src = File('${Directory.systemTemp.createTempSync().path}/page.jpg')
        ..writeAsBytesSync([1, 2, 3]);
      await tester.pumpWidget(
        testApp(McpCardScreen(pickPhoto: (_) async => src.path)),
      );
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('Take a photo'));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pumpAndSettle();
      final photos = await tester.runAsync(McpPhotoStore.list);
      expect(photos, hasLength(1));
      await tester.runAsync(McpPhotoStore.deleteAll);
    });
  });

  group('screens', () {
    testWidgets('add a number, then call it from Warning Signs', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(testApp(const BirthPlanScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add a number'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Sunita');
      await tester.enterText(
        find.widgetWithText(TextField, 'Phone number'),
        '98765 43210',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Sunita'), findsOneWidget);

      dialled.clear();
      await tester.pumpWidget(testApp(const WarningScreen()));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.textContaining('Call Sunita', skipOffstage: false),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Call Sunita'));
      await tester.pumpAndSettle();
      expect(dialled, ['9876543210']);
    });

    testWidgets('a bad phone number is refused', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(testApp(const BirthPlanScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add a number'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Name'), 'X');
      await tester.enterText(
        find.widgetWithText(TextField, 'Phone number'),
        'abc',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        find.text('Please enter a phone number using digits.'),
        findsOneWidget,
      );
    });

    testWidgets('family share sends the previewed message', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({
        'birth_plan_v1': '{"hospital":"PHC Rampur"}',
      });
      shared.clear();
      await tester.pumpWidget(testApp(const FamilyShareScreen()));
      await tester.pumpAndSettle();
      expect(find.textContaining('Hospital: PHC Rampur'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Share'), 200);
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(shared.single, contains('PHC Rampur'));
      expect(shared.single, contains('call 112'));
    });

    testWidgets('hospital bag ticks count up', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(testApp(const HospitalBagScreen()));
      await tester.pumpAndSettle();
      final total = HospitalBagContent.suggestions.length;
      expect(find.text('0 of $total ready'), findsOneWidget);
      await tester.ensureVisible(
        find.text('Sanitary pads', skipOffstage: false),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sanitary pads'));
      await tester.pumpAndSettle();
      final saved = await HospitalBagStore.load();
      expect(saved.bag.ticked, {'pads'});
    });
  });
}

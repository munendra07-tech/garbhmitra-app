import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:garbhmitra/main.dart';

import 'test_app.dart';

void main() {
  testWidgets('home shows motto, demo notice and all sections', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const GarbhMitraApp());
    await tester.pumpAndSettle();
    expect(
      find.text('Use what you have. Do what you can. Stay safe.'),
      findsOneWidget,
    );
    expect(find.textContaining('Demo version'), findsOneWidget);
    for (final title in [
      // In the order they appear on the home screen (the list is scrolled
      // downwards only).
      'Pregnancy Timeline',
      'Appointments',
      'Medication List',
      'Questions for my doctor',
      'Daily reminders',
      'Dal and rice',
      'Warning Signs',
      'Learn',
      'My data',
      'About and privacy',
    ]) {
      // The list is longer than the test screen, so scroll to each one.
      await tester.scrollUntilVisible(
        find.text(title),
        100,
        scrollable: find.byType(Scrollable).first,
        // The home screen keeps getting longer as sections are added.
        maxScrolls: 200,
      );
      expect(find.text(title), findsOneWidget, reason: title);
    }
  });

  testWidgets('tapping a section opens it', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const GarbhMitraApp());
    await tester.pumpAndSettle();
    await openSection(tester, 'Appointments');
    expect(find.textContaining('No upcoming appointments'), findsOneWidget);
  });

  testWidgets('every section opens without an error', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const GarbhMitraApp());
    await tester.pumpAndSettle();
    final titles = [
      'Pregnancy Timeline',
      'Appointments',
      'Dal and rice',
      'Questions for my doctor',
      'Daily reminders',
      'Medication List',
      'Learn',
      'Warning Signs',
      'My data',
      'About and privacy',
    ];
    for (final title in titles) {
      await openSection(tester, title);
      expect(tester.takeException(), isNull, reason: title);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('daily wellbeing cards open the right screens', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const GarbhMitraApp());
    await tester.pumpAndSettle();
    await openSection(tester, 'Water');
    expect(find.text('Daily reminders'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openSection(tester, 'Rest and breaks');
    expect(find.text('Daily reminders'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openSection(tester, 'Gentle movement');
    expect(find.text('Staying active'), findsOneWidget);
    expect(find.text("Your doctor's advice comes first"), findsOneWidget);
  });

  testWidgets('kitchen cards swipe sideways and open the Food screen', (
    tester,
  ) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const GarbhMitraApp());
    await tester.pumpAndSettle();
    for (final dish in [
      'Dal and rice',
      'Roti and sabzi',
      'Millets',
      'Fruit and curd',
    ]) {
      await openSection(tester, dish);
      expect(find.widgetWithText(AppBar, 'Food'), findsOneWidget, reason: dish);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('journey picture follows the saved pregnancy date', (
    tester,
  ) async {
    usePhoneSize(tester);
    String asset() => find
        .byType(Image)
        .evaluate()
        .map((e) => (e.widget as Image).image)
        .map((p) => p is ResizeImage ? p.imageProvider : p)
        .whereType<AssetImage>()
        .map((a) => a.assetName)
        .firstWhere((n) => n.contains('journey_'));

    Future<void> showJourney() => tester.scrollUntilVisible(
      find.text('Your journey'),
      150,
      scrollable: find.byType(Scrollable).first,
    );

    // No date saved: the seed.
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const GarbhMitraApp());
    await tester.pumpAndSettle();
    await showJourney();
    await tester.pumpAndSettle();
    expect(asset(), contains('journey_seed'));

    // About 20 weeks: the sprout.
    final lmp = DateTime.now().subtract(const Duration(days: 20 * 7 + 2));
    final iso =
        '${lmp.year.toString().padLeft(4, '0')}-'
        '${lmp.month.toString().padLeft(2, '0')}-'
        '${lmp.day.toString().padLeft(2, '0')}';
    SharedPreferences.setMockInitialValues({
      'pregnancy_date_kind_v1': 'lmp',
      'pregnancy_date_v1': iso,
    });
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const GarbhMitraApp());
    await tester.pumpAndSettle();
    await showJourney();
    await tester.pumpAndSettle();
    expect(asset(), contains('journey_sprout'));
  });

  testWidgets('warning card stays red and has no picture', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const GarbhMitraApp());
    await tester.pumpAndSettle();
    final homeList = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Warning Signs'),
      150,
      scrollable: homeList,
    );
    final card = find
        .ancestor(
          of: find.text('Warning Signs'),
          matching: find.byType(Material),
        )
        .first;
    expect(
      find.descendant(of: card, matching: find.byType(Image)),
      findsNothing,
    );
    final material = tester.widget<Material>(card);
    expect(material.color!.r, greaterThan(material.color!.g));
  });
}

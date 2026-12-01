import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/content_catalog.dart';
import 'package:garbhmitra/data/content_translations.dart';
import 'package:garbhmitra/data/learn_content.dart';
import 'package:garbhmitra/l10n/app_localizations.dart';
import 'package:garbhmitra/screens/food_screen.dart';
import 'package:garbhmitra/screens/learn_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// docs/translations/content_english.json is the list the translation
/// sheets are made from. To refresh it after changing content, run:
///   flutter test test/content_translation_test.dart --dart-define=UPDATE_CONTENT_LIST=true
/// then: python tool/translation_sheet.py content-export
const _update = bool.fromEnvironment('UPDATE_CONTENT_LIST');

void main() {
  final file = File('docs/translations/content_english.json');
  final items = ContentCatalog.items();
  final english = items.map((i) => i.english).toSet();

  test('content list for translators is up to date', () {
    final json = const JsonEncoder.withIndent('  ').convert([
      for (final i in items) {'where': i.where, 'english': i.english},
    ]);
    if (_update) {
      file.writeAsStringSync('$json\n');
    }
    expect(
      file.existsSync() && file.readAsStringSync().trim() == json.trim(),
      isTrue,
      reason:
          'Content changed. Run: flutter test '
          'test/content_translation_test.dart '
          '--dart-define=UPDATE_CONTENT_LIST=true , then '
          'python tool/translation_sheet.py content-export',
    );
  });

  for (final code in ['te', 'hi']) {
    test('$code content translations match current English content', () {
      final table = ContentTranslations.table(code);
      final stale = table.keys.where((k) => !english.contains(k)).toList();
      expect(stale, isEmpty, reason: 'translations for old English: $stale');
      for (final e in table.entries) {
        expect(e.value.trim(), isNotEmpty, reason: e.key);
      }
    });
  }

  test('missing translations fall back to English', () {
    expect(
      ContentTranslations.text('te', 'Not in any table'),
      'Not in any table',
    );
    expect(ContentTranslations.text('en', 'Rice'), 'Rice');
  });

  testWidgets('Telugu Learn topic shows translated headings and points', (
    tester,
  ) async {
    await tester.pumpWidget(
      _inLanguage('te', LearnTopicScreen(topic: LearnLibrary.byId('sleep')!)),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(ContentTranslations.text('te', 'Sleeping position')),
      findsOneWidget,
    );
    expect(find.text('Sleeping position'), findsNothing);
  });

  testWidgets('Telugu food list shows Telugu names but saves English', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(_inLanguage('te', const FoodScreen()));
    await tester.pumpAndSettle();
    final grains = ContentTranslations.text('te', 'Rice');
    // Open the grains group, then tick rice.
    final group = find.text(
      lookupAppLocalizations(const Locale('te')).foodGroupGrains,
    );
    await tester.scrollUntilVisible(
      group,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(group);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(grains));
    await tester.tap(find.text(grains));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('food_at_home_v1'), contains('Rice'));
  });

  test('emergency number stays 112 in every translation', () {
    for (final code in ['te', 'hi']) {
      ContentTranslations.table(code).forEach((en, tr) {
        if (en.contains('112')) {
          expect(tr, contains('112'), reason: '$code: $en');
        }
      });
    }
  });
}

Widget _inLanguage(String code, Widget home) => MaterialApp(
  locale: Locale(code),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

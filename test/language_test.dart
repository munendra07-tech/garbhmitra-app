import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/app_language.dart';
import 'package:garbhmitra/l10n/app_localizations.dart';
import 'package:garbhmitra/logic/read_aloud.dart';
import 'package:garbhmitra/main.dart';
import 'package:garbhmitra/screens/language_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

void main() {
  tearDown(() {
    AppLanguages.current.value = AppLanguages.defaultLocale;
    AppLanguages.needsChoice = false;
  });

  test('the app ships English, Telugu and Hindi', () {
    final codes = AppLocalizations.supportedLocales
        .map((l) => l.languageCode)
        .toSet();
    expect(codes, {'en', 'te', 'hi'});
    expect(AppLanguages.all.map((l) => l.code).toSet(), codes);
  });

  test('untranslated lines fall back to English', () {
    final te = lookupAppLocalizations(const Locale('te'));
    final en = lookupAppLocalizations(const Locale('en'));
    // Every line must exist; any not yet translated equals the English.
    expect(te.appTitle, isNotEmpty);
    expect(te.commonDraftNotReviewed, isNotEmpty);
    expect(en.languageTitle, 'Language');
  });

  test('translation files only hold real ids and keep placeholders', () {
    final en = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    RegExp ph = RegExp(r'\{(\w+)(?:\}|,)');
    Set<String> names(String s) =>
        ph.allMatches(s).map((m) => m.group(1)!).toSet();
    for (final code in ['te', 'hi']) {
      final arb = jsonDecode(
        File('lib/l10n/app_$code.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      expect(arb['@@locale'], code);
      for (final e in arb.entries) {
        if (e.key.startsWith('@')) continue;
        expect(en.containsKey(e.key), isTrue, reason: '$code: ${e.key}');
        expect(
          names(e.value as String),
          names(en[e.key] as String),
          reason: '$code: ${e.key} placeholders',
        );
      }
    }
  });

  test('English is the default; the choice is saved', () async {
    SharedPreferences.setMockInitialValues({});
    await AppLanguages.load();
    expect(AppLanguages.current.value, const Locale('en'));
    expect(AppLanguages.needsChoice, isTrue, reason: 'first start asks');

    await AppLanguages.choose('te');
    expect(AppLanguages.current.value, const Locale('te'));
    AppLanguages.current.value = null;
    await AppLanguages.load();
    expect(AppLanguages.current.value, const Locale('te'));
    expect(AppLanguages.needsChoice, isFalse);

    // "Same as the phone" is kept after a restart.
    await AppLanguages.choose(null);
    expect(AppLanguages.current.value, isNull);
    await AppLanguages.load();
    expect(AppLanguages.current.value, isNull);

    // Unknown saved values fall back to English.
    SharedPreferences.setMockInitialValues({'app_language_v1': 'xx'});
    await AppLanguages.load();
    expect(AppLanguages.current.value, const Locale('en'));
  });

  testWidgets('choosing Telugu changes the app language at once', (
    tester,
  ) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const GarbhMitraApp());
    await tester.pumpAndSettle();
    await tester.pumpWidget(testApp(const LanguageScreen()));
    await tester.pumpAndSettle();
    expect(find.text('తెలుగు'), findsOneWidget);
    expect(find.text('हिन्दी'), findsOneWidget);
    await tester.tap(find.text('తెలుగు'));
    await tester.pumpAndSettle();
    expect(AppLanguages.current.value, const Locale('te'));
  });

  for (final code in ['te', 'hi']) {
    testWidgets('$code home has no blanket draft notice and fits at 2x', (
      tester,
    ) async {
      usePhoneSize(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      SharedPreferences.setMockInitialValues({});
      AppLanguages.current.value = Locale(code);
      await tester.pumpWidget(const GarbhMitraApp());
      await tester.pumpAndSettle();
      expect(find.textContaining('AI'), findsNothing);
      // Scroll the whole home screen: nothing may overflow.
      final home = find.byType(Scrollable).first;
      for (var i = 0; i < 60; i++) {
        await tester.drag(home, const Offset(0, -400));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  test('read aloud uses one voice per language block', () {
    final out = ReadAloud.chunksByLanguage(const [
      SpokenPart('draft', 'te'),
      SpokenPart('Title', 'en'),
      SpokenPart('Point', 'en'),
      SpokenPart('general', 'te'),
    ]);
    expect(out.map((p) => p.language).toList(), ['te', 'en', 'te']);
    expect(out[1].text, 'Title\nPoint');
  });

  test('everyday and medical sheets are separate files', () {
    for (final f in ['telugu', 'hindi']) {
      for (final name in [
        '$f.csv',
        'medical_$f.csv',
        'content_$f.csv',
        'medical_content_$f.csv',
      ]) {
        expect(
          File('docs/translations/$name').existsSync(),
          isTrue,
          reason: name,
        );
      }
      for (final name in ['medical_$f.csv', 'medical_content_$f.csv']) {
        expect(
          File('docs/translations/$name').readAsLinesSync().first,
          contains('Review status'),
          reason: name,
        );
      }
      expect(
        File('docs/translations/$f.csv').readAsLinesSync().first,
        contains('Review status'),
      );
    }
  });

  test('medical content is in its own generated files', () {
    for (final code in ['te', 'hi']) {
      expect(
        File('lib/data/medical_content_$code.g.dart').readAsStringSync(),
        contains('MEDICAL content'),
      );
    }
  });
}

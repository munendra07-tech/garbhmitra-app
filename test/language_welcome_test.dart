import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/app_language.dart';
import 'package:garbhmitra/l10n/app_localizations.dart';
import 'package:garbhmitra/logic/app_lock.dart';
import 'package:garbhmitra/logic/auth_service.dart';
import 'package:garbhmitra/main.dart';
import 'package:garbhmitra/screens/app_lock_screen.dart';
import 'package:garbhmitra/screens/auth_phone_screen.dart';
import 'package:garbhmitra/screens/language_screen.dart';
import 'package:garbhmitra/screens/my_data_screen.dart';
import 'package:garbhmitra/screens/warning_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

/// Wraps [home] like the real app, in [code].
Widget _inLanguage(String code, Widget home) => MaterialApp(
  locale: Locale(code),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  tearDown(() {
    AppLanguages.current.value = AppLanguages.defaultLocale;
    AppLanguages.needsChoice = false;
  });

  group('first start', () {
    testWidgets('asks once, English chosen; Telugu switches at once', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await AppLanguages.load();
      expect(AppLanguages.needsChoice, isTrue);
      await tester.pumpWidget(const GarbhMitraApp());
      await tester.pumpAndSettle();

      // The title in all three languages.
      for (final code in ['en', 'te', 'hi']) {
        expect(
          find.text(lookupAppLocalizations(Locale(code)).languageWelcomeTitle),
          findsOneWidget,
          reason: code,
        );
      }
      expect(find.text('Continue'), findsOneWidget);

      await tester.tap(find.text('తెలుగు'));
      await tester.pumpAndSettle();
      final te = lookupAppLocalizations(const Locale('te'));
      expect(find.text(te.languageWelcomeContinue), findsOneWidget);
      await tester.tap(find.text(te.languageWelcomeContinue));
      await tester.pumpAndSettle();

      // Home, in Telugu, and the choice is kept for the next start.
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(
        Localizations.localeOf(tester.element(find.byType(HomeScreen))),
        const Locale('te'),
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_language_v1'), 'te');
      await AppLanguages.load();
      expect(AppLanguages.needsChoice, isFalse);
      expect(AppLanguages.current.value, const Locale('te'));
    });

    testWidgets('Continue without choosing keeps English', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await AppLanguages.load();
      await tester.pumpWidget(const GarbhMitraApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_language_v1'), 'en');
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('a saved choice skips the welcome screen', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({'app_language_v1': 'hi'});
      await AppLanguages.load();
      await tester.pumpWidget(const GarbhMitraApp());
      await tester.pumpAndSettle();
      final hi = lookupAppLocalizations(const Locale('hi'));
      expect(find.text(hi.languageWelcomeContinue), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    for (final code in ['en', 'te', 'hi']) {
      testWidgets('[$code] welcome screen fits at 2x text', (tester) async {
        usePhoneSize(tester);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        SharedPreferences.setMockInitialValues({});
        await AppLanguages.load();
        AppLanguages.current.value = Locale(code);
        await tester.pumpWidget(const GarbhMitraApp());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('settings', () {
    testWidgets('My data shows the language and opens the choice', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({'app_language_v1': 'te'});
      await AppLanguages.load();
      await tester.pumpWidget(testApp(const MyDataScreen()));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('తెలుగు'),
        200,
        scrollable: find.byType(Scrollable),
      );
      await tester.tap(find.text('తెలుగు'));
      await tester.pumpAndSettle();
      expect(find.byType(LanguageScreen), findsOneWidget);
    });
  });

  group('health wording waiting for review', () {
    for (final code in ['te', 'hi']) {
      testWidgets('[$code] health screens say so', (tester) async {
        usePhoneSize(tester);
        SharedPreferences.setMockInitialValues({});
        await tester.pumpWidget(_inLanguage(code, const WarningScreen()));
        await tester.pumpAndSettle();
        expect(
          find.text(
            lookupAppLocalizations(Locale(code)).medicalReviewPendingNotice,
          ),
          findsOneWidget,
        );
      });
    }

    testWidgets('[en] no such note', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(_inLanguage('en', const WarningScreen()));
      await tester.pumpAndSettle();
      expect(
        find.text(
          lookupAppLocalizations(const Locale('en')).medicalReviewPendingNotice,
        ),
        findsNothing,
      );
    });

    testWidgets('everyday screens are never marked', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(_inLanguage('te', const MyDataScreen()));
      await tester.pumpAndSettle();
      expect(
        find.text(
          lookupAppLocalizations(const Locale('te')).medicalReviewPendingNotice,
        ),
        findsNothing,
      );
    });
  });

  group('sign-in preview and lock screen in every language', () {
    for (final code in ['en', 'te', 'hi']) {
      testWidgets('[$code] sign-in screen fits at 2x text', (tester) async {
        usePhoneSize(tester);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(
          _inLanguage(
            code,
            const AuthPhoneScreen(service: PreviewAuthService()),
          ),
        );
        await tester.pumpAndSettle();
        final t = lookupAppLocalizations(Locale(code));
        expect(find.text(t.authWelcomeTitle), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('[$code] lock screen fits at 2x text', (tester) async {
        usePhoneSize(tester);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        AppLock.auth = _NoAnswer();
        addTearDown(AppLock.debugReset);
        await tester.pumpWidget(_inLanguage(code, const AppLockScreen()));
        await tester.pumpAndSettle();
        final t = lookupAppLocalizations(Locale(code));
        expect(find.text(t.lockTitle), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}

class _NoAnswer implements DeviceAuth {
  @override
  Future<UnlockResult> check(String reason) async => UnlockResult.failed;
}

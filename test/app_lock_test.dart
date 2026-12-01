import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/l10n/app_localizations.dart';
import 'package:garbhmitra/logic/app_lock.dart';
import 'package:garbhmitra/logic/my_data.dart';
import 'package:garbhmitra/screens/app_lock_screen.dart';
import 'package:garbhmitra/screens/my_data_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'flutter_test_config.dart' show dialled;
import 'test_app.dart';

/// Pretend phone check: answers from [answers] in order, then [fallback].
class _FakeAuth implements DeviceAuth {
  final List<UnlockResult> answers;
  final UnlockResult fallback;
  int calls = 0;
  _FakeAuth(this.answers, {this.fallback = UnlockResult.failed});

  @override
  Future<UnlockResult> check(String reason) async {
    calls++;
    return answers.isNotEmpty ? answers.removeAt(0) : fallback;
  }
}

Widget _lockedApp() => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => AppLockGate(child: child!),
  home: Builder(
    builder: (context) => Scaffold(
      body: Column(
        children: [
          const Text('private home'),
          ElevatedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const Scaffold(body: Text('private page')),
              ),
            ),
            child: const Text('open page'),
          ),
        ],
      ),
    ),
  ),
);

void main() {
  late DateTime clock;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppLock.debugReset();
    clock = DateTime(2026, 11, 11, 9);
    AppLock.now = () => clock;
  });

  tearDown(AppLock.debugReset);

  group('timing', () {
    test('off: never locks', () async {
      await AppLock.load(lockNow: true);
      expect(AppLock.locked.value, isFalse);
      AppLock.appLeft();
      clock = clock.add(const Duration(hours: 1));
      AppLock.appReturned();
      expect(AppLock.locked.value, isFalse);
    });

    test(
      'on: locks at start-up and after 5 minutes away, not before',
      () async {
        SharedPreferences.setMockInitialValues({'app_lock_v1': true});
        await AppLock.load(lockNow: true);
        expect(AppLock.locked.value, isTrue);
        AppLock.locked.value = false;

        AppLock.appLeft();
        clock = clock.add(const Duration(minutes: 4, seconds: 59));
        AppLock.appReturned();
        expect(AppLock.locked.value, isFalse);

        AppLock.appLeft();
        clock = clock.add(const Duration(minutes: 5));
        AppLock.appReturned();
        expect(AppLock.locked.value, isTrue);
      },
    );
  });

  group('unlocking', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({'app_lock_v1': true});
      await AppLock.load(lockNow: true);
    });

    test('the phone saying yes unlocks', () async {
      AppLock.auth = _FakeAuth([UnlockResult.ok]);
      expect(await AppLock.unlock('r'), UnlockResult.ok);
      expect(AppLock.locked.value, isFalse);
    });

    test('cancel or failure stays locked', () async {
      AppLock.auth = _FakeAuth([UnlockResult.failed]);
      await AppLock.unlock('r');
      expect(AppLock.locked.value, isTrue);
    });

    test('no screen lock any more: lock switched off, app opens', () async {
      AppLock.auth = _FakeAuth([UnlockResult.noScreenLock]);
      await AppLock.unlock('r');
      expect(AppLock.locked.value, isFalse);
      expect(AppLock.enabled.value, isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('app_lock_v1'), isNull);
    });

    test('Delete all my data also switches the lock off', () async {
      await MyData.deleteAll(cancelNotifications: () async {});
      expect(AppLock.enabled.value, isFalse);
      expect(AppLock.locked.value, isFalse);
    });
  });

  group('lock screen', () {
    testWidgets('hides the app until the phone confirms', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({'app_lock_v1': true});
      await AppLock.load(lockNow: true);
      final auth = _FakeAuth([UnlockResult.failed, UnlockResult.ok]);
      AppLock.auth = auth;
      await tester.pumpWidget(_lockedApp());
      await tester.pumpAndSettle();

      // Asked once by itself; she cancelled.
      expect(auth.calls, 1);
      expect(find.text('GarbhMitra is locked'), findsOneWidget);
      expect(find.text('private home'), findsNothing);

      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(find.text('GarbhMitra is locked'), findsNothing);
      expect(find.text('private home'), findsOneWidget);
    });

    testWidgets('112 can be called without unlocking', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({'app_lock_v1': true});
      await AppLock.load(lockNow: true);
      AppLock.auth = _FakeAuth([]);
      dialled.clear();
      await tester.pumpWidget(_lockedApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Call 112'));
      await tester.pumpAndSettle();
      expect(dialled, ['112']);
      expect(find.text('GarbhMitra is locked'), findsOneWidget);
    });

    testWidgets('Back does nothing behind the lock screen', (tester) async {
      usePhoneSize(tester);
      await AppLock.install();
      AppLock.auth = _FakeAuth([], fallback: UnlockResult.ok);
      await tester.pumpWidget(_lockedApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('open page'));
      await tester.pumpAndSettle();
      expect(find.text('private page'), findsOneWidget);

      AppLock.auth = _FakeAuth([]);
      AppLock.locked.value = true;
      await tester.pumpAndSettle();
      final handled = await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(handled, isTrue);

      AppLock.auth = _FakeAuth([UnlockResult.ok]);
      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      // The page she had open is still there.
      expect(find.text('private page'), findsOneWidget);
    });

    testWidgets('fits at 2x text', (tester) async {
      usePhoneSize(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      SharedPreferences.setMockInitialValues({'app_lock_v1': true});
      await AppLock.load(lockNow: true);
      AppLock.auth = _FakeAuth([]);
      await tester.pumpWidget(_lockedApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Call 112'), findsOneWidget);
    });
  });

  group('switch in My data', () {
    Future<void> openSwitch(WidgetTester tester) async {
      usePhoneSize(tester);
      await tester.pumpWidget(testApp(const MyDataScreen()));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Lock GarbhMitra'),
        200,
        scrollable: find.byType(Scrollable),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('on and off each need the phone check', (tester) async {
      final auth = _FakeAuth([UnlockResult.ok, UnlockResult.failed]);
      AppLock.auth = auth;
      await openSwitch(tester);
      await tester.tap(find.text('Lock GarbhMitra'));
      await tester.pumpAndSettle();
      expect(AppLock.enabled.value, isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('app_lock_v1'), isTrue);
      expect(find.text('App lock is on.'), findsOneWidget);

      // Someone else cannot switch it off without the phone's check.
      await tester.tap(find.text('Lock GarbhMitra'));
      await tester.pumpAndSettle();
      expect(AppLock.enabled.value, isTrue);
      expect(auth.calls, 2);
    });

    testWidgets('no screen lock on the phone: explains, stays off', (
      tester,
    ) async {
      AppLock.auth = _FakeAuth([UnlockResult.noScreenLock]);
      await openSwitch(tester);
      await tester.tap(find.text('Lock GarbhMitra'));
      await tester.pumpAndSettle();
      expect(AppLock.enabled.value, isFalse);
      expect(find.textContaining('Set a screen lock'), findsOneWidget);
    });
  });
}

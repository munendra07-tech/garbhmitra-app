import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/logic/auth_service.dart';
import 'package:garbhmitra/logic/indian_mobile.dart';
import 'package:garbhmitra/screens/about_screen.dart';
import 'package:garbhmitra/screens/auth_phone_screen.dart';

import 'test_app.dart';

/// A plain start page, so tests can check "Go to home" comes back here.
class _Start extends StatelessWidget {
  const _Start();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: ElevatedButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                const AuthPhoneScreen(service: PreviewAuthService()),
          ),
        ),
        child: const Text('start page'),
      ),
    ),
  );
}

Future<void> _open(WidgetTester tester, {double textScale = 1}) async {
  usePhoneSize(tester);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(testApp(const _Start()));
  await tester.tap(find.text('start page'));
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) async {
  // Lists build only what is near the screen, so scroll down to it first.
  if (find.text(text).evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      find.text(text),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
  }
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// Scrolls the page back to the top, then types into its text field.
Future<void> _type(WidgetTester tester, String text) async {
  await tester.drag(find.byType(ListView).last, const Offset(0, 5000));
  await tester.pumpAndSettle();
  // At large text sizes the field may be below the screen.
  await tester.scrollUntilVisible(
    find.byType(TextField),
    200,
    scrollable: find
        .descendant(
          of: find.byType(ListView).last,
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
}

Future<void> _enterNumberAndSend(WidgetTester tester, String button) async {
  await _type(tester, '98765 43210');
  await _tapText(tester, button);
}

void main() {
  group('IndianMobile', () {
    test('accepts 10 digits starting 6-9, with common extras', () {
      expect(IndianMobile.digits('9876543210'), '9876543210');
      expect(IndianMobile.digits('98765 43210'), '9876543210');
      expect(IndianMobile.digits('+91 98765-43210'), '9876543210');
      expect(IndianMobile.digits('919876543210'), '9876543210');
      expect(IndianMobile.digits('09876543210'), '9876543210');
      expect(IndianMobile.international('6000000000'), '+916000000000');
    });

    test('refuses wrong numbers', () {
      for (final bad in ['', '12345', '5876543210', '98765432101', 'abc']) {
        expect(IndianMobile.digits(bad), isNull, reason: bad);
      }
    });

    test('shows the number in an easy-to-read form', () {
      expect(IndianMobile.display('9876543210'), '+91 98765 43210');
    });
  });

  testWidgets('a wrong number shows a message and goes nowhere', (
    tester,
  ) async {
    await _open(tester);
    expect(find.text('Welcome back'), findsOneWidget);
    await _type(tester, '12345');
    await _tapText(tester, 'Continue');
    expect(
      find.text(
        'Enter a 10-digit mobile number that starts with 6, 7, 8 or 9.',
      ),
      findsOneWidget,
    );
    expect(find.text('Verify your number'), findsNothing);
  });

  testWidgets('sign in: code screen, timer, change number, done', (
    tester,
  ) async {
    await _open(tester);
    expect(find.textContaining('Preview only'), findsOneWidget);
    await _enterNumberAndSend(tester, 'Continue');

    expect(find.text('Verify your number'), findsOneWidget);
    expect(
      find.text('Enter the 6-digit code sent to +91 98765 43210'),
      findsOneWidget,
    );
    expect(find.textContaining('Preview only'), findsOneWidget);
    expect(find.text('Resend code in 1:00'), findsOneWidget);
    await tester.pump(const Duration(seconds: 15));
    expect(find.text('Resend code in 0:45'), findsOneWidget);
    await tester.pump(const Duration(seconds: 46));
    expect(find.text('Resend code'), findsOneWidget);
    await _tapText(tester, 'Resend code');
    expect(find.text('A new code has been sent.'), findsOneWidget);
    expect(find.text('Resend code in 1:00'), findsOneWidget);

    // Back to change the number: it is still filled in.
    await _tapText(tester, 'Change mobile number');
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('98765 43210'), findsOneWidget);
    await _tapText(tester, 'Continue');

    // Too short, then the preview's wrong code, then a right one.
    await _type(tester, '123');
    await _tapText(tester, 'Verify');
    expect(find.text('Enter all 6 digits.'), findsOneWidget);
    await _type(tester, '000000');
    await _tapText(tester, 'Verify');
    expect(
      find.text('That code did not match. Please check it and try again.'),
      findsOneWidget,
    );
    await _type(tester, '12ab3456');
    await tester.pump();
    expect(find.text('5'), findsOneWidget, reason: 'digits only, in boxes');
    await _tapText(tester, 'Verify');

    expect(find.text('Welcome to GarbhMitra!'), findsOneWidget);
    expect(
      find.text(
        'This was a preview. No account was created and nothing was saved.',
      ),
      findsOneWidget,
    );
    await _tapText(tester, 'Go to home');
    expect(find.text('start page'), findsOneWidget);
  });

  testWidgets('register: code, then the optional profile, then done', (
    tester,
  ) async {
    await _open(tester);
    await _tapText(tester, 'New here? Create an account');
    expect(find.text('Create your account'), findsOneWidget);
    await _enterNumberAndSend(tester, 'Send code');
    await _type(tester, '123456');
    await _tapText(tester, 'Verify');

    expect(find.text('A little about you'), findsOneWidget);
    expect(find.text('Not chosen'), findsOneWidget);
    await _type(tester, 'Lakshmi');
    await _tapText(tester, 'Continue');
    expect(find.text('Welcome to GarbhMitra!'), findsOneWidget);
    // Back from the welcome screen does not return to the code screens.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('start page'), findsOneWidget);
  });

  testWidgets('sign-in screens lay out at 2x text without overflow', (
    tester,
  ) async {
    await _open(tester, textScale: 2);
    await _tapText(tester, 'New here? Create an account');
    await _enterNumberAndSend(tester, 'Send code');
    await _type(tester, '123456');
    await _tapText(tester, 'Verify');
    await _tapText(tester, 'Continue');
    expect(find.text('Welcome to GarbhMitra!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('About shows the preview entry in development builds', (
    tester,
  ) async {
    usePhoneSize(tester);
    await tester.pumpWidget(testApp(const AboutScreen()));
    await _tapText(tester, 'Sign-in screens (preview)');
    expect(find.text('Welcome back'), findsOneWidget);
  });

  test('sign-in pictures exist and are small', () {
    final src = Directory('lib/screens')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.contains('auth_'))
        .map((f) => f.readAsStringSync())
        .join();
    final paths = RegExp(r'assets/images/auth/[a-z_]+\.webp')
        .allMatches(src)
        .map((m) => m.group(0)!)
        .toSet();
    expect(paths.length, 5);
    for (final p in paths) {
      expect(File(p).existsSync(), isTrue, reason: p);
      expect(File(p).lengthSync(), lessThan(60 * 1024), reason: p);
    }
  });
}

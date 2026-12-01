import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/l10n/app_localizations.dart';

/// Makes the test screen the size of a common Android phone
/// (1080 x 2400 pixels, about 411 x 914 on screen) instead of the default
/// 800 x 600, so tests see what users see.
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

/// On the home screen: scrolls the home list until [title] is fully on
/// screen, then taps it. Uses the home list itself (not the first list
/// found anywhere), so it works however long the home screen gets.
Future<void> openSection(WidgetTester tester, String title) async {
  final homeList = find
      .descendant(
        of: find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == 'HomeScreen',
        ),
        matching: find.byType(Scrollable),
      )
      .first;
  // Start from the top, so tiles above the current position are found too.
  await tester.drag(homeList, const Offset(0, 20000));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.text(title),
    150,
    scrollable: homeList,
    // The home screen is long at large text sizes.
    maxScrolls: 200,
  );
  await tester.ensureVisible(find.text(title));
  await tester.pumpAndSettle();
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
}

/// Wraps a screen the same way the real app does (with translations),
/// so widget tests see the same English text as users.
Widget testApp(Widget home) => MaterialApp(
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

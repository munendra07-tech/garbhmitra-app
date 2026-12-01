import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garbhmitra/data/food_choices_store.dart';
import 'package:garbhmitra/data/food_content.dart';
import 'package:garbhmitra/screens/food_screen.dart';

import 'test_app.dart';

Future<void> _openGroup(WidgetTester tester, String group) async {
  await tester.scrollUntilVisible(
    find.text(group),
    150,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.text(group));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('saved ticks are shown when the screen opens', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({
      'food_at_home_v1': ['Rice'],
    });
    await tester.pumpWidget(testApp(const FoodScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Foods at home: 1'), findsOneWidget);
    expect(find.text('1 at home'), findsOneWidget);
  });

  testWidgets('ticking a food saves it, and Clear ticks removes it', (
    tester,
  ) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(testApp(const FoodScreen()));
    await tester.pumpAndSettle();

    await _openGroup(tester, 'Grains and millets');
    await tester.tap(find.text('Rice'));
    await tester.pumpAndSettle();
    expect((await FoodChoicesStore.load()).atHome, {'Rice'});

    await tester.scrollUntilVisible(
      find.text('Clear ticks'),
      -150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Clear ticks'));
    await tester.pumpAndSettle();
    expect((await FoodChoicesStore.load()).atHome, isEmpty);
    expect(find.text('Foods at home: 0'), findsOneWidget);
  });

  testWidgets('fish and chicken show only for non-vegetarian', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(testApp(const FoodScreen()));
    await tester.pumpAndSettle();

    // Vegetarian (default): no fish, chicken or egg groups.
    expect(find.text('Fish and seafood', skipOffstage: false), findsNothing);
    expect(find.text('Chicken', skipOffstage: false), findsNothing);
    expect(find.text('Eggs', skipOffstage: false), findsNothing);

    await tester.tap(find.text('Non-vegetarian'));
    await tester.pumpAndSettle();
    expect((await FoodChoicesStore.load()).diet, DietType.nonVegetarian);
    await _openGroup(tester, 'Fish and seafood');
    expect(find.text('Rohu'), findsOneWidget);
    // The fish group shows its sourced safety note.
    expect(find.textContaining('high in mercury'), findsOneWidget);
    expect(
      find.textContaining('Open Government Licence v3.0', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.textContaining('NHS', skipOffstage: false), findsNothing);
  });

  testWidgets('vegan hides milk foods', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(testApp(const FoodScreen()));
    await tester.pumpAndSettle();
    expect(
      find.text('Milk and milk foods', skipOffstage: false),
      findsOneWidget,
    );
    await tester.tap(find.text('Vegan (no milk)'));
    await tester.pumpAndSettle();
    expect(find.text('Milk and milk foods', skipOffstage: false), findsNothing);
  });
}

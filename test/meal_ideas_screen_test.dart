import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/food_content.dart';
import 'package:garbhmitra/screens/meal_ideas_screen.dart';

import 'test_app.dart';

Widget _wrap(Widget w) => testApp(w);

void main() {
  testWidgets('shows draft notice and a ready meal', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const MealIdeasScreen(
          atHome: {'Rice', 'Toor dal'},
          diet: DietType.vegetarian,
        ),
      ),
    );
    expect(find.textContaining('DRAFT'), findsOneWidget);
    expect(find.text('Dal-chawal'), findsOneWidget);
  });

  testWidgets('nothing at home shows a friendly hint', (tester) async {
    await tester.pumpWidget(
      _wrap(const MealIdeasScreen(atHome: {}, diet: DietType.vegetarian)),
    );
    expect(find.textContaining('No full match yet'), findsOneWidget);
  });
}

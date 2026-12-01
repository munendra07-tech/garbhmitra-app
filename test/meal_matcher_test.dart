import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/food_content.dart';
import 'package:garbhmitra/data/meal_ideas.dart';
import 'package:garbhmitra/logic/meal_matcher.dart';

void main() {
  test('every meal idea uses only foods from the food list', () {
    final names = FoodLibrary.items.map((f) => f.name).toSet();
    for (final idea in MealIdeaLibrary.ideas) {
      expect(idea.needs, isNotEmpty, reason: '${idea.id} needs nothing');
      for (final n in idea.needs) {
        expect(names.contains(n), isTrue, reason: '${idea.id}: "$n" unknown');
      }
    }
  });

  test('meal idea ids and names are unique', () {
    final ids = MealIdeaLibrary.ideas.map((i) => i.id).toList();
    final names = MealIdeaLibrary.ideas.map((i) => i.name).toList();
    expect(ids.toSet().length, ids.length);
    expect(names.toSet().length, names.length);
  });

  test('reviewed ideas must have source, reviewer and review date', () {
    for (final i in MealIdeaLibrary.ideas) {
      if (i.status == FoodReviewStatus.clinicallyReviewed) {
        expect(i.source.startsWith('None'), isFalse, reason: i.id);
        expect(i.reviewedBy, isNotNull, reason: i.id);
        expect(i.reviewedOn, isNotNull, reason: i.id);
      }
    }
  });

  test('nothing at home gives no ready meals', () {
    final m = matchMeals(atHome: {}, diet: DietType.containsEgg);
    expect(m.ready, isEmpty);
  });

  test('rice and toor dal makes dal-chawal ready', () {
    final m = matchMeals(
      atHome: {'Rice', 'Toor dal'},
      diet: DietType.vegetarian,
    );
    expect(m.ready.map((i) => i.id), contains('dal_chawal'));
  });

  test('one missing food is listed as almost, with its name', () {
    final m = matchMeals(atHome: {'Rice'}, diet: DietType.vegetarian);
    final dal = m.almost.firstWhere((a) => a.idea.id == 'dal_chawal');
    expect(dal.missing, 'Toor dal');
    expect(m.ready.map((i) => i.id), isNot(contains('dal_chawal')));
  });

  test('two missing foods are not shown at all', () {
    final m = matchMeals(atHome: {'Rice'}, diet: DietType.vegetarian);
    final all = [
      ...m.ready.map((i) => i.id),
      ...m.almost.map((a) => a.idea.id),
    ];
    expect(all, isNot(contains('lauki_dal')));
  });

  test('vegetarian never shows egg dishes, even if egg is ticked', () {
    final m = matchMeals(
      atHome: {'Egg, fully cooked', 'Rice', 'Wheat roti (chapati)'},
      diet: DietType.vegetarian,
    );
    final all = [
      ...m.ready.map((i) => i.needs),
      ...m.almost.map((a) => a.idea.needs),
    ];
    expect(all.any((n) => n.contains('Egg, fully cooked')), isFalse);
  });

  test('egg diet shows egg dishes when egg is at home', () {
    final m = matchMeals(
      atHome: {'Egg, fully cooked', 'Rice'},
      diet: DietType.containsEgg,
    );
    expect(m.ready.map((i) => i.id), contains('egg_curry_rice'));
  });

  test('unknown ticked names are ignored safely', () {
    final m = matchMeals(atHome: {'Not a food'}, diet: DietType.containsEgg);
    expect(m.ready, isEmpty);
  });
}

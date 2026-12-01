import '../data/food_content.dart';
import '../data/meal_ideas.dart';

/// A meal idea that is missing exactly one food.
class AlmostMeal {
  final MealIdea idea;
  final String missing;
  const AlmostMeal(this.idea, this.missing);
}

class MealMatches {
  /// Every food needed is at home.
  final List<MealIdea> ready;

  /// Only one food is missing.
  final List<AlmostMeal> almost;

  const MealMatches(this.ready, this.almost);
}

/// Matches meal ideas against the foods the user has at home.
///
/// Ideas that need a food not allowed by [diet] are never shown.
/// Ticked foods that are not allowed by [diet] are ignored, so switching
/// to vegetarian never shows an egg dish.
MealMatches matchMeals({
  required Set<String> atHome,
  required DietType diet,
  List<MealIdea> ideas = MealIdeaLibrary.ideas,
  List<FoodItem> foods = FoodLibrary.items,
}) {
  final allowed = FoodLibrary.forDietFrom(
    foods,
    diet,
  ).map((f) => f.name).toSet();
  final have = atHome.intersection(allowed);

  final ready = <MealIdea>[];
  final almost = <AlmostMeal>[];

  for (final idea in ideas) {
    if (idea.needs.isEmpty) continue;
    if (!idea.needs.every(allowed.contains)) continue;
    final missing = idea.needs.where((n) => !have.contains(n)).toList();
    if (missing.isEmpty) {
      ready.add(idea);
    } else if (missing.length == 1 && idea.needs.length > 1) {
      almost.add(AlmostMeal(idea, missing.first));
    }
  }
  return MealMatches(ready, almost);
}

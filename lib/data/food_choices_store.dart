import 'package:shared_preferences/shared_preferences.dart';

import 'food_content.dart';

/// The user's diet choice and the foods they ticked as "at home".
/// Kept only on this device. Not sensitive, so if saved data cannot be
/// read we simply start again with nothing ticked.
class FoodChoices {
  final DietType diet;
  final Set<String> atHome;
  const FoodChoices(this.diet, this.atHome);

  static const empty = FoodChoices(DietType.vegetarian, {});
}

class FoodChoicesStore {
  static const String _dietKey = 'food_diet_v1';
  static const String _atHomeKey = 'food_at_home_v1';

  static Future<FoodChoices> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dietName = prefs.getString(_dietKey);
      final diet = DietType.values.firstWhere(
        (d) => d.name == dietName,
        orElse: () => DietType.vegetarian,
      );
      // Drop names that are no longer in the food list.
      final known = FoodLibrary.items.map((f) => f.name).toSet();
      final saved = prefs.getStringList(_atHomeKey) ?? const [];
      final atHome = saved.where(known.contains).toSet();
      return FoodChoices(diet, atHome);
    } catch (_) {
      return FoodChoices.empty;
    }
  }

  static Future<void> save(FoodChoices choices) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dietKey, choices.diet.name);
    await prefs.setStringList(_atHomeKey, choices.atHome.toList()..sort());
  }

  /// Removes the saved choices from this device.
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_dietKey);
    await prefs.remove(_atHomeKey);
  }
}

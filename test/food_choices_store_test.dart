import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garbhmitra/data/food_choices_store.dart';
import 'package:garbhmitra/data/food_content.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('nothing saved gives vegetarian and nothing ticked', () async {
    final c = await FoodChoicesStore.load();
    expect(c.diet, DietType.vegetarian);
    expect(c.atHome, isEmpty);
  });

  test('saved choices load back exactly', () async {
    await FoodChoicesStore.save(
      const FoodChoices(DietType.containsEgg, {'Rice', 'Egg, fully cooked'}),
    );
    final c = await FoodChoicesStore.load();
    expect(c.diet, DietType.containsEgg);
    expect(c.atHome, {'Rice', 'Egg, fully cooked'});
  });

  test('foods no longer in the list are dropped', () async {
    SharedPreferences.setMockInitialValues({
      'food_at_home_v1': ['Rice', 'Old removed food'],
    });
    final c = await FoodChoicesStore.load();
    expect(c.atHome, {'Rice'});
  });

  test('unknown diet value falls back to vegetarian', () async {
    SharedPreferences.setMockInitialValues({'food_diet_v1': 'nonsense'});
    final c = await FoodChoicesStore.load();
    expect(c.diet, DietType.vegetarian);
  });

  test('wrong data type starts fresh instead of crashing', () async {
    SharedPreferences.setMockInitialValues({'food_at_home_v1': 42});
    final c = await FoodChoicesStore.load();
    expect(c.atHome, isEmpty);
  });

  test('clear removes saved choices', () async {
    await FoodChoicesStore.save(
      const FoodChoices(DietType.containsEgg, {'Rice'}),
    );
    await FoodChoicesStore.clear();
    final c = await FoodChoicesStore.load();
    expect(c.diet, DietType.vegetarian);
    expect(c.atHome, isEmpty);
  });
}

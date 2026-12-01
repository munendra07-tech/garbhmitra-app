import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/food_content.dart';
import 'package:garbhmitra/data/meal_ideas.dart';
import 'package:garbhmitra/logic/meal_matcher.dart';

void main() {
  test('vegetarian shows plant and milk foods only', () {
    final list = FoodLibrary.forDiet(DietType.vegetarian);
    expect(list, isNotEmpty);
    expect(
      list.every((f) => f.kind == FoodKind.plant || f.kind == FoodKind.dairy),
      isTrue,
    );
  });

  test('vegetarian + egg adds eggs but never meat or fish', () {
    final list = FoodLibrary.forDiet(DietType.containsEgg);
    expect(list.any((f) => f.kind == FoodKind.egg), isTrue);
    expect(list.any((f) => f.kind == FoodKind.nonVeg), isFalse);
  });

  test('non-vegetarian shows everything', () {
    expect(
      FoodLibrary.forDiet(DietType.nonVegetarian).length,
      FoodLibrary.items.length,
    );
  });

  test('vegan shows plant foods only (no milk, egg, meat or fish)', () {
    final list = FoodLibrary.forDiet(DietType.vegan);
    expect(list, isNotEmpty);
    expect(list.every((f) => f.kind == FoodKind.plant), isTrue);
  });

  test('chicken, fish and meat groups are non-vegetarian', () {
    for (final f in FoodLibrary.items) {
      if ({
        FoodGroup.chicken,
        FoodGroup.fish,
        FoodGroup.meat,
      }.contains(f.group)) {
        expect(f.kind, FoodKind.nonVeg, reason: f.name);
        expect(f.allowedIn(DietType.vegetarian), isFalse, reason: f.name);
        expect(f.allowedIn(DietType.containsEgg), isFalse, reason: f.name);
      }
    }
  });

  test('food names are not empty and not duplicated', () {
    final names = FoodLibrary.items.map((f) => f.name).toList();
    expect(names.every((n) => n.trim().isNotEmpty), isTrue);
    expect(names.toSet().length, names.length);
  });

  test('original food names are kept, so saved ticks still work', () {
    final names = FoodLibrary.items.map((f) => f.name).toSet();
    for (final old in [
      'Rice',
      'Wheat roti (chapati)',
      'Ragi (finger millet)',
      'Jowar (sorghum)',
      'Bajra (pearl millet)',
      'Toor dal',
      'Moong dal',
      'Chana (chickpeas)',
      'Rajma (kidney beans)',
      'Palak (spinach)',
      'Methi (fenugreek leaves)',
      'Carrot',
      'Pumpkin',
      'Bottle gourd (lauki)',
      'Banana',
      'Guava',
      'Orange',
      'Curd (dahi)',
      'Boiled milk',
      'Egg, fully cooked',
    ]) {
      expect(names, contains(old));
    }
  });

  test('every food has a source; IFCT codes look right and are unique', () {
    final codes = <String>[];
    for (final f in FoodLibrary.items) {
      expect(f.source.startsWith('None'), isFalse, reason: f.name);
      if (f.ifctCode != null) {
        expect(
          RegExp(r'^[A-T]\d{3}$').hasMatch(f.ifctCode!),
          isTrue,
          reason: f.name,
        );
        codes.add(f.ifctCode!);
      }
    }
    expect(codes.toSet().length, codes.length);
  });

  test('foods that safety sources advise against are not listed', () {
    final names = FoodLibrary.items.map((f) => f.name.toLowerCase());
    for (final banned in [
      'liver',
      'shark',
      'swordfish',
      'marlin',
      'king mackerel',
      'tuna',
      'raw',
      'unpasteurised',
    ]) {
      expect(
        names.where(
          (n) =>
              RegExp('\\b$banned\\b').hasMatch(n) &&
              n != 'raw banana (plantain)',
        ),
        isEmpty,
        reason: banned,
      );
    }
  });

  test(
    'egg, chicken, fish, meat and milk groups have a sourced safety note',
    () {
      for (final g in [
        FoodGroup.eggs,
        FoodGroup.chicken,
        FoodGroup.fish,
        FoodGroup.meat,
        FoodGroup.dairy,
      ]) {
        final note = FoodLibrary.groupNotes[g];
        expect(note, isNotNull, reason: g.name);
        expect(note!.text.trim(), isNotEmpty);
        expect(note.source.trim(), isNotEmpty);
      }
    },
  );

  test('safety notes never credit the NHS on screen and show the OGL line', () {
    // NHS terms 3.6(b): reworded NHS text must not be attributed to the NHS.
    final nhs = RegExp(r'\bNHS\b');
    for (final note in FoodLibrary.groupNotes.values) {
      expect(nhs.hasMatch(note.text), isFalse, reason: note.text);
      expect(nhs.hasMatch(note.source), isFalse, reason: note.source);
      if (note.source.contains(ukPublicSource)) {
        expect(note.ogl, isTrue, reason: note.text);
      }
    }
  });

  test('vegan meal ideas never use milk, egg, meat or fish', () {
    final everything = FoodLibrary.items.map((f) => f.name).toSet();
    final m = matchMeals(atHome: everything, diet: DietType.vegan);
    final kinds = {for (final f in FoodLibrary.items) f.name: f.kind};
    for (final idea in m.ready) {
      for (final n in idea.needs) {
        expect(kinds[n], FoodKind.plant, reason: '${idea.id} uses $n');
      }
    }
    expect(m.ready, isNotEmpty);
  });

  test('vegetarian meal ideas never use egg, meat or fish', () {
    final everything = FoodLibrary.items.map((f) => f.name).toSet();
    final m = matchMeals(atHome: everything, diet: DietType.vegetarian);
    final ids = m.ready.map((i) => i.id).toSet();
    expect(ids, isNot(contains('chicken_rice')));
    expect(ids, isNot(contains('egg_curry_rice')));
    expect(ids, contains('dal_chawal'));
  });

  test('non-vegetarian meal ideas include chicken and fish dishes', () {
    final m = matchMeals(
      atHome: {'Chicken', 'Rohu', 'Rice'},
      diet: DietType.nonVegetarian,
    );
    expect(
      m.ready.map((i) => i.id),
      containsAll(['chicken_rice', 'rohu_rice']),
    );
    expect(MealIdeaLibrary.ideas.length, greaterThanOrEqualTo(30));
  });

  test('reviewed entries must have source, reviewer and review date', () {
    for (final f in FoodLibrary.items) {
      if (f.status == FoodReviewStatus.clinicallyReviewed) {
        expect(f.reviewedBy, isNotNull, reason: '${f.name} reviewer');
        expect(f.reviewedOn, isNotNull, reason: '${f.name} date');
      }
    }
  });
}

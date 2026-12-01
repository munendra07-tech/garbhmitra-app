import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Keeps illustrations present and light, so the app stays small on
/// phones with little storage and mobile data (docs/image_assets.md).
void main() {
  test('hero illustration exists and is small', () {
    final f = File('assets/images/hero_mother_garden.webp');
    expect(f.existsSync(), isTrue);
    expect(f.lengthSync(), lessThan(180 * 1024));
  });

  for (final name in ['wellbeing_water', 'wellbeing_rest', 'wellbeing_walk']) {
    test('$name illustration exists and is small', () {
      final f = File('assets/images/$name.webp');
      expect(f.existsSync(), isTrue);
      expect(f.lengthSync(), lessThan(90 * 1024));
    });
  }

  // The home screen set (docs/image_assets.md). care_medicines is left out
  // on purpose: the supplied picture showed medicines.
  for (final name in [
    'journey_seed',
    'journey_sprout',
    'journey_bloom',
    'care_appointments',
    'care_questions',
    'food_dal_chawal',
    'food_roti_sabzi',
    'food_millets',
    'food_fruit_curd',
    'more_learn_reading',
    'more_my_data',
    'more_family_tea',
  ]) {
    test('garbhmitra/$name illustration exists and is small', () {
      final f = File('assets/images/garbhmitra/$name.webp');
      expect(f.existsSync(), isTrue);
      expect(f.lengthSync(), lessThan(90 * 1024));
    });
  }

  test('every picture the home screen names is a real file', () {
    final src =
        File('lib/screens/home_screen.dart').readAsStringSync() +
        File('lib/logic/journey_stage.dart').readAsStringSync();
    final paths = RegExp(r"assets/images/[a-z_/]+\.webp")
        .allMatches(src)
        .map((m) => m.group(0)!)
        .toSet();
    expect(paths, isNotEmpty);
    for (final p in paths) {
      expect(File(p).existsSync(), isTrue, reason: p);
    }
  });

  test('all illustrations together stay under 2 MB', () {
    final total = Directory('assets/images')
        .listSync(recursive: true)
        .whereType<File>()
        .fold<int>(0, (sum, f) => sum + f.lengthSync());
    expect(total, lessThan(2 * 1024 * 1024));
  });

  test('images folder is registered in pubspec.yaml', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('- assets/images/'),
    );
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('- assets/images/garbhmitra/'),
    );
  });
}

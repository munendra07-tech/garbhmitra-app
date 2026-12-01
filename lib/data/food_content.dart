// Common Indian foods list.
// IMPORTANT: this list only names common foods. It is NOT a recommendation
// and makes no health claims. Every entry is draft until a qualified
// dietitian or doctor has reviewed it. Do not mark an entry as reviewed
// without a real source, a reviewer's name and a review date.
//
// Where the foods come from (checked 9 Nov 2026):
// - Food names and codes: ICMR-National Institute of Nutrition, "Indian Food
//   Composition Tables 2017" (IFCT 2017), https://nin.res.in/ebooks/IFCT2017.pdf
//   Each food keeps its IFCT code so nutrient values can be added later
//   (Phase 2) from exactly the same entry.
// - Safety notes for eggs, meat, fish and milk: NHS (UK) "Foods to avoid in
//   pregnancy" (https://www.nhs.uk/pregnancy/keeping-well/foods-to-avoid/,
//   page last reviewed 15 Jun 2026) and US FDA "Advice about eating fish"
//   (content current as of 5 Mar 2024, advice revised Oct 2021).
//   NHS content is Open Government Licence v3.0, but the NHS terms (3.6(b))
//   forbid crediting reworded text to the NHS. So the app shows it as
//   "UK public-sector pregnancy advice" plus the OGL line (GroupNote.ogl)
//   and never names the NHS on screen (tested).
//
// Saved ticks are stored by food name, so NEVER rename an existing food.
// A test checks that the original names are still here.

enum FoodReviewStatus { draft, clinicallyReviewed }

/// The user's diet choice. The names are saved on the phone, so do not
/// rename them (vegetarian and containsEgg existed first).
enum DietType { vegetarian, containsEgg, nonVegetarian, vegan }

enum FoodGroup {
  grains,
  pulses,
  greens,
  vegetables,
  fruits,
  nutsSeeds,
  dairy,
  eggs,
  chicken,
  fish,
  meat,
}

/// What kind of food it is, which decides the diets that show it.
enum FoodKind { plant, dairy, egg, nonVeg }

const String ifctSource = 'ICMR-NIN Indian Food Composition Tables 2017';

/// NHS "Foods to avoid in pregnancy" (reviewed 15 Jun 2026), shown without
/// naming the NHS because the text is reworded (see the note at the top).
const String ukPublicSource =
    'UK public-sector pregnancy advice (checked 9 Nov 2026)';
const String fdaSource =
    'US FDA, Advice about eating fish, revised Oct 2021 (page 5 Mar 2024)';

class FoodItem {
  final String name;
  final FoodGroup group;

  /// IFCT 2017 food code (for example 'A015'), or null if the food is not
  /// in IFCT 2017.
  final String? ifctCode;
  final String? reviewedBy;
  final String? reviewedOn;
  final FoodReviewStatus status;

  /// Used only when the food has no IFCT code.
  final String? otherSource;

  const FoodItem({
    required this.name,
    required this.group,
    required this.ifctCode,
    this.otherSource,
    this.reviewedBy,
    this.reviewedOn,
    this.status = FoodReviewStatus.draft,
  });

  String get source => ifctCode != null
      ? '$ifctSource, code $ifctCode'
      : (otherSource ?? 'None (placeholder)');

  FoodKind get kind => switch (group) {
    FoodGroup.dairy => FoodKind.dairy,
    FoodGroup.eggs => FoodKind.egg,
    FoodGroup.chicken || FoodGroup.fish || FoodGroup.meat => FoodKind.nonVeg,
    _ => FoodKind.plant,
  };

  /// Vegan: plant foods only. Vegetarian: plus milk foods. Vegetarian with
  /// egg: plus eggs. Non-vegetarian: everything.
  bool allowedIn(DietType diet) => switch (diet) {
    DietType.vegan => kind == FoodKind.plant,
    DietType.vegetarian => kind == FoodKind.plant || kind == FoodKind.dairy,
    DietType.containsEgg => kind != FoodKind.nonVeg,
    DietType.nonVegetarian => true,
  };
}

/// A short, calm food-safety note shown under a food group heading.
/// Facts only, each with its source. Draft until clinically reviewed.
class GroupNote {
  final String text;
  final String source;

  /// True when the Open Government Licence line must be shown.
  final bool ogl;
  const GroupNote(this.text, this.source, {this.ogl = false});
}

class FoodLibrary {
  static const List<FoodItem> items = [
    // Grains and millets
    FoodItem(name: 'Rice', group: FoodGroup.grains, ifctCode: 'A015'),
    FoodItem(
      name: 'Wheat roti (chapati)',
      group: FoodGroup.grains,
      ifctCode: 'A019', // wheat flour, atta
    ),
    FoodItem(
      name: 'Ragi (finger millet)',
      group: FoodGroup.grains,
      ifctCode: 'A010',
    ),
    FoodItem(
      name: 'Jowar (sorghum)',
      group: FoodGroup.grains,
      ifctCode: 'A005',
    ),
    FoodItem(
      name: 'Bajra (pearl millet)',
      group: FoodGroup.grains,
      ifctCode: 'A003',
    ),
    FoodItem(name: 'Maize (makka)', group: FoodGroup.grains, ifctCode: 'A006'),
    FoodItem(
      name: 'Rice flakes (poha)',
      group: FoodGroup.grains,
      ifctCode: 'A011',
    ),
    FoodItem(name: 'Brown rice', group: FoodGroup.grains, ifctCode: 'A013'),
    FoodItem(
      name: 'Semolina (rava, sooji)',
      group: FoodGroup.grains,
      ifctCode: 'A022',
    ),
    FoodItem(name: 'Barley (jau)', group: FoodGroup.grains, ifctCode: 'A004'),
    FoodItem(
      name: 'Little millet (samai, kutki)',
      group: FoodGroup.grains,
      ifctCode: 'A016',
    ),
    FoodItem(
      name: 'Kodo millet (varagu)',
      group: FoodGroup.grains,
      ifctCode: 'A017',
    ),

    // Pulses and dals
    FoodItem(name: 'Toor dal', group: FoodGroup.pulses, ifctCode: 'B021'),
    FoodItem(name: 'Moong dal', group: FoodGroup.pulses, ifctCode: 'B010'),
    FoodItem(
      name: 'Chana (chickpeas)',
      group: FoodGroup.pulses,
      ifctCode: 'B002',
    ),
    FoodItem(
      name: 'Rajma (kidney beans)',
      group: FoodGroup.pulses,
      ifctCode: 'B020',
    ),
    FoodItem(name: 'Masoor dal', group: FoodGroup.pulses, ifctCode: 'B013'),
    FoodItem(name: 'Urad dal', group: FoodGroup.pulses, ifctCode: 'B003'),
    FoodItem(name: 'Chana dal', group: FoodGroup.pulses, ifctCode: 'B001'),
    FoodItem(name: 'Whole moong', group: FoodGroup.pulses, ifctCode: 'B011'),
    FoodItem(name: 'Lobia (cowpea)', group: FoodGroup.pulses, ifctCode: 'B005'),
    FoodItem(
      name: 'Horse gram (kulthi)',
      group: FoodGroup.pulses,
      ifctCode: 'B012',
    ),
    FoodItem(
      name: 'Dried peas (matar)',
      group: FoodGroup.pulses,
      ifctCode: 'B017',
    ),
    FoodItem(name: 'Soybean', group: FoodGroup.pulses, ifctCode: 'B024'),
    FoodItem(
      name: 'Moth bean (matki)',
      group: FoodGroup.pulses,
      ifctCode: 'B016',
    ),

    // Green leafy vegetables
    FoodItem(
      name: 'Palak (spinach)',
      group: FoodGroup.greens,
      ifctCode: 'C033',
    ),
    FoodItem(
      name: 'Methi (fenugreek leaves)',
      group: FoodGroup.greens,
      ifctCode: 'C020',
    ),
    FoodItem(
      name: 'Drumstick leaves (moringa)',
      group: FoodGroup.greens,
      ifctCode: 'C019',
    ),
    FoodItem(
      name: 'Amaranth leaves (chaulai)',
      group: FoodGroup.greens,
      ifctCode: 'C002',
    ),
    FoodItem(
      name: 'Mustard leaves (sarson)',
      group: FoodGroup.greens,
      ifctCode: 'C026',
    ),
    FoodItem(name: 'Bathua leaves', group: FoodGroup.greens, ifctCode: 'C008'),
    FoodItem(
      name: 'Colocasia leaves (arbi patta)',
      group: FoodGroup.greens,
      ifctCode: 'C018',
    ),
    FoodItem(name: 'Radish leaves', group: FoodGroup.greens, ifctCode: 'C031'),
    FoodItem(
      name: 'Gongura (gogu) leaves',
      group: FoodGroup.greens,
      ifctCode: 'C022',
    ),
    FoodItem(name: 'Cabbage', group: FoodGroup.greens, ifctCode: 'C015'),

    // Other vegetables, roots and tubers
    FoodItem(name: 'Carrot', group: FoodGroup.vegetables, ifctCode: 'F002'),
    FoodItem(name: 'Pumpkin', group: FoodGroup.vegetables, ifctCode: 'D066'),
    FoodItem(
      name: 'Bottle gourd (lauki)',
      group: FoodGroup.vegetables,
      ifctCode: 'D009',
    ),
    FoodItem(
      name: 'Brinjal (baingan)',
      group: FoodGroup.vegetables,
      ifctCode: 'D031',
    ),
    FoodItem(
      name: 'Ladies finger (bhindi)',
      group: FoodGroup.vegetables,
      ifctCode: 'D056',
    ),
    FoodItem(name: 'Tomato', group: FoodGroup.vegetables, ifctCode: 'D076'),
    FoodItem(
      name: 'Cauliflower',
      group: FoodGroup.vegetables,
      ifctCode: 'D036',
    ),
    FoodItem(
      name: 'French beans',
      group: FoodGroup.vegetables,
      ifctCode: 'D049',
    ),
    FoodItem(
      name: 'Cluster beans (gawar)',
      group: FoodGroup.vegetables,
      ifctCode: 'D039',
    ),
    FoodItem(
      name: 'Drumstick (moringa pods)',
      group: FoodGroup.vegetables,
      ifctCode: 'D046',
    ),
    FoodItem(
      name: 'Ridge gourd (turai)',
      group: FoodGroup.vegetables,
      ifctCode: 'D068',
    ),
    FoodItem(
      name: 'Bitter gourd (karela)',
      group: FoodGroup.vegetables,
      ifctCode: 'D005',
    ),
    FoodItem(name: 'Ash gourd', group: FoodGroup.vegetables, ifctCode: 'D001'),
    FoodItem(name: 'Green peas', group: FoodGroup.vegetables, ifctCode: 'D061'),
    FoodItem(
      name: 'Raw banana (plantain)',
      group: FoodGroup.vegetables,
      ifctCode: 'D063',
    ),
    FoodItem(
      name: 'Ivy gourd (tindora, kovai)',
      group: FoodGroup.vegetables,
      ifctCode: 'D054',
    ),
    FoodItem(name: 'Beetroot', group: FoodGroup.vegetables, ifctCode: 'F001'),
    FoodItem(name: 'Potato', group: FoodGroup.vegetables, ifctCode: 'F006'),
    FoodItem(
      name: 'Sweet potato (shakarkandi)',
      group: FoodGroup.vegetables,
      ifctCode: 'F013',
    ),
    FoodItem(
      name: 'Elephant yam (suran)',
      group: FoodGroup.vegetables,
      ifctCode: 'F017',
    ),

    // Fruits (ripe)
    FoodItem(name: 'Banana', group: FoodGroup.fruits, ifctCode: 'E012'),
    FoodItem(name: 'Guava', group: FoodGroup.fruits, ifctCode: 'E028'),
    FoodItem(name: 'Orange', group: FoodGroup.fruits, ifctCode: 'E047'),
    FoodItem(name: 'Apple', group: FoodGroup.fruits, ifctCode: 'E001'),
    FoodItem(name: 'Mango (ripe)', group: FoodGroup.fruits, ifctCode: 'E039'),
    FoodItem(
      name: 'Amla (Indian gooseberry)',
      group: FoodGroup.fruits,
      ifctCode: 'E021',
    ),
    FoodItem(name: 'Pomegranate', group: FoodGroup.fruits, ifctCode: 'E055'),
    FoodItem(
      name: 'Sapota (chikoo)',
      group: FoodGroup.fruits,
      ifctCode: 'E060',
    ),
    FoodItem(
      name: 'Sweet lime (mosambi)',
      group: FoodGroup.fruits,
      ifctCode: 'E034',
    ),
    FoodItem(name: 'Watermelon', group: FoodGroup.fruits, ifctCode: 'E065'),
    FoodItem(
      name: 'Jackfruit (ripe)',
      group: FoodGroup.fruits,
      ifctCode: 'E030',
    ),
    FoodItem(name: 'Dates (khajur)', group: FoodGroup.fruits, ifctCode: 'E018'),
    FoodItem(name: 'Muskmelon', group: FoodGroup.fruits, ifctCode: 'E045'),

    // Nuts and seeds
    FoodItem(
      name: 'Groundnut (peanut)',
      group: FoodGroup.nutsSeeds,
      ifctCode: 'H012',
    ),
    FoodItem(
      name: 'Sesame seeds (til)',
      group: FoodGroup.nutsSeeds,
      ifctCode: 'H011',
    ),
    FoodItem(
      name: 'Coconut (fresh)',
      group: FoodGroup.nutsSeeds,
      ifctCode: 'H007',
    ),
    FoodItem(
      name: 'Flaxseed (alsi)',
      group: FoodGroup.nutsSeeds,
      ifctCode: 'H014',
    ),
    FoodItem(name: 'Almond', group: FoodGroup.nutsSeeds, ifctCode: 'H001'),

    // Milk and milk foods
    FoodItem(
      name: 'Curd (dahi)',
      group: FoodGroup.dairy,
      ifctCode: null,
      otherSource:
          'Common household food; not listed in IFCT 2017 (needs dietitian '
          'confirmation)',
    ),
    FoodItem(
      name: 'Boiled milk',
      group: FoodGroup.dairy,
      ifctCode: 'L002', // cow milk, whole
    ),
    FoodItem(name: 'Paneer', group: FoodGroup.dairy, ifctCode: 'L003'),

    // Eggs
    FoodItem(
      name: 'Egg, fully cooked',
      group: FoodGroup.eggs,
      ifctCode: 'M004', // poultry egg, whole, boiled
    ),

    // Chicken
    FoodItem(name: 'Chicken', group: FoodGroup.chicken, ifctCode: 'N003'),
    FoodItem(
      name: 'Country chicken (desi murgi)',
      group: FoodGroup.chicken,
      ifctCode: 'N007',
    ),

    // Fish and seafood. Not listed on purpose: shark, swordfish, marlin-type
    // fish and tuna (see the fish note), and anything raw.
    FoodItem(name: 'Rohu', group: FoodGroup.fish, ifctCode: 'S006'),
    FoodItem(name: 'Catla', group: FoodGroup.fish, ifctCode: 'S002'),
    FoodItem(name: 'Hilsa (ilish)', group: FoodGroup.fish, ifctCode: 'P017'),
    FoodItem(
      name: 'Indian mackerel (bangda, ayala)',
      group: FoodGroup.fish,
      ifctCode: 'P034',
    ),
    FoodItem(
      name: 'Sardine (mathi, tarli)',
      group: FoodGroup.fish,
      ifctCode: 'P071',
    ),
    FoodItem(name: 'Pomfret', group: FoodGroup.fish, ifctCode: 'P057'),
    FoodItem(name: 'Mullet', group: FoodGroup.fish, ifctCode: 'P039'),
    FoodItem(name: 'Tilapia', group: FoodGroup.fish, ifctCode: 'P083'),
    FoodItem(
      name: 'Bombay duck (bombil)',
      group: FoodGroup.fish,
      ifctCode: 'P007',
    ),
    FoodItem(
      name: 'Pearl spot (karimeen)',
      group: FoodGroup.fish,
      ifctCode: 'P026',
    ),
    FoodItem(
      name: 'Anchovy (natholi)',
      group: FoodGroup.fish,
      ifctCode: 'P003',
    ),
    FoodItem(name: 'Prawns', group: FoodGroup.fish, ifctCode: 'S009'),
    FoodItem(name: 'Crab', group: FoodGroup.fish, ifctCode: 'Q005'),

    // Mutton and other meat. Liver is not listed on purpose (see the note).
    // Beef and pork are not listed: owner's decision (9 Nov 2026), following
    // common Indian practice.
    FoodItem(
      name: 'Goat meat (mutton)',
      group: FoodGroup.meat,
      ifctCode: 'O001',
    ),
    FoodItem(name: 'Sheep meat', group: FoodGroup.meat, ifctCode: 'O014'),
  ];

  /// Calm food-safety facts shown under a group heading. Draft.
  static const Map<FoodGroup, GroupNote> groupNotes = {
    FoodGroup.dairy: GroupNote(
      'UK public-health advice is to avoid unpasteurised (raw) milk and foods '
      'made from it, and lists paneer made from pasteurised milk as safe. Boiling milk '
      'at home is common in India; a dietitian is to confirm this wording.',
      ukPublicSource,
      ogl: true,
    ),
    FoodGroup.eggs: GroupNote(
      'Eat eggs well cooked, with the white and yolk set. UK advice is to '
      'avoid raw or runny eggs unless they carry a UK safety mark, which '
      'eggs sold in India do not.',
      ukPublicSource,
      ogl: true,
    ),
    FoodGroup.chicken: GroupNote(
      'Cook chicken until it is steaming hot all the way through, with no '
      'pink meat or blood.',
      ukPublicSource,
      ogl: true,
    ),
    FoodGroup.meat: GroupNote(
      'Cook meat until no pink or blood remains. Liver is not listed: UK '
      'public-health advice is to avoid liver and liver products in pregnancy because '
      'they are very high in vitamin A.',
      ukPublicSource,
      ogl: true,
    ),
    FoodGroup.fish: GroupNote(
      'Cook fish and prawns fully; avoid raw shellfish. Shark, swordfish, '
          'marlin and king mackerel are not listed because they are high in '
          'mercury (US FDA). UK advice is no more than 2 portions of oily '
          'fish, such as mackerel or sardines, a week in pregnancy.',
      '$ukPublicSource; $fdaSource',
      ogl: true,
    ),
  };

  /// Returns the foods that match the chosen diet.
  static List<FoodItem> forDiet(DietType diet) => forDietFrom(items, diet);

  /// Same as [forDiet] but for any list (used by tests and meal matching).
  static List<FoodItem> forDietFrom(List<FoodItem> list, DietType diet) =>
      list.where((f) => f.allowedIn(diet)).toList();
}

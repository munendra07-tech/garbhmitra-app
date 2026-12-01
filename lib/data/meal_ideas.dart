// Simple meal ideas built from foods in FoodLibrary.
// IMPORTANT: these are everyday meal names only. They are NOT a diet plan,
// make no health claims, and are draft until a qualified dietitian has
// reviewed them. Do not mark an idea as reviewed without a real source,
// a reviewer's name and a review date.

import 'food_content.dart';

class MealIdea {
  final String id;
  final String name;

  /// Names of the foods needed. Each must match a FoodItem.name exactly
  /// (a test checks this).
  final List<String> needs;

  final String source;
  final String? reviewedBy;
  final String? reviewedOn;
  final FoodReviewStatus status;

  const MealIdea({
    required this.id,
    required this.name,
    required this.needs,
    this.source = 'None (placeholder)',
    this.reviewedBy,
    this.reviewedOn,
    this.status = FoodReviewStatus.draft,
  });
}

class MealIdeaLibrary {
  static const List<MealIdea> ideas = [
    MealIdea(id: 'dal_chawal', name: 'Dal-chawal', needs: ['Rice', 'Toor dal']),
    MealIdea(
      id: 'khichdi',
      name: 'Moong dal khichdi',
      needs: ['Rice', 'Moong dal'],
    ),
    MealIdea(
      id: 'rajma_chawal',
      name: 'Rajma-chawal',
      needs: ['Rajma (kidney beans)', 'Rice'],
    ),
    MealIdea(
      id: 'curd_rice',
      name: 'Curd rice',
      needs: ['Rice', 'Curd (dahi)'],
    ),
    MealIdea(
      id: 'palak_roti',
      name: 'Palak sabzi with roti',
      needs: ['Palak (spinach)', 'Wheat roti (chapati)'],
    ),
    MealIdea(
      id: 'chana_roti',
      name: 'Chana curry with roti',
      needs: ['Chana (chickpeas)', 'Wheat roti (chapati)'],
    ),
    MealIdea(
      id: 'pumpkin_roti',
      name: 'Pumpkin sabzi with roti',
      needs: ['Pumpkin', 'Wheat roti (chapati)'],
    ),
    MealIdea(
      id: 'lauki_dal',
      name: 'Lauki dal with rice',
      needs: ['Bottle gourd (lauki)', 'Toor dal', 'Rice'],
    ),
    MealIdea(
      id: 'carrot_moong',
      name: 'Moong dal with carrot',
      needs: ['Moong dal', 'Carrot'],
    ),
    MealIdea(
      id: 'ragi_dal',
      name: 'Ragi roti with dal',
      needs: ['Ragi (finger millet)', 'Toor dal'],
    ),
    MealIdea(
      id: 'jowar_methi',
      name: 'Jowar bhakri with methi sabzi',
      needs: ['Jowar (sorghum)', 'Methi (fenugreek leaves)'],
    ),
    MealIdea(
      id: 'bajra_curd',
      name: 'Bajra roti with curd',
      needs: ['Bajra (pearl millet)', 'Curd (dahi)'],
    ),
    MealIdea(
      id: 'banana_curd',
      name: 'Banana with curd',
      needs: ['Banana', 'Curd (dahi)'],
    ),
    MealIdea(
      id: 'egg_curry_rice',
      name: 'Egg curry with rice',
      needs: ['Egg, fully cooked', 'Rice'],
    ),
    MealIdea(
      id: 'egg_bhurji_roti',
      name: 'Egg bhurji with roti',
      needs: ['Egg, fully cooked', 'Wheat roti (chapati)'],
    ),

    // Added 9 Nov 2026 (Phase 1). Everyday dishes from different regions.
    MealIdea(
      id: 'masoor_rice',
      name: 'Masoor dal with rice',
      needs: ['Masoor dal', 'Rice'],
    ),
    MealIdea(
      id: 'sambar_rice',
      name: 'Drumstick sambar with rice',
      needs: ['Toor dal', 'Drumstick (moringa pods)', 'Rice'],
    ),
    MealIdea(
      id: 'poha_peas',
      name: 'Poha with peas',
      needs: ['Rice flakes (poha)', 'Green peas'],
    ),
    MealIdea(
      id: 'veg_upma',
      name: 'Vegetable upma',
      needs: ['Semolina (rava, sooji)', 'Carrot'],
    ),
    MealIdea(
      id: 'sarson_makki',
      name: 'Sarson ka saag with makki roti',
      needs: ['Mustard leaves (sarson)', 'Maize (makka)'],
    ),
    MealIdea(
      id: 'aloo_matar_roti',
      name: 'Aloo-matar with roti',
      needs: ['Potato', 'Green peas', 'Wheat roti (chapati)'],
    ),
    MealIdea(
      id: 'bhindi_roti',
      name: 'Bhindi sabzi with roti',
      needs: ['Ladies finger (bhindi)', 'Wheat roti (chapati)'],
    ),
    MealIdea(
      id: 'baingan_jowar',
      name: 'Baingan sabzi with jowar bhakri',
      needs: ['Brinjal (baingan)', 'Jowar (sorghum)'],
    ),
    MealIdea(
      id: 'kulthi_rice',
      name: 'Horse gram (kulthi) dal with rice',
      needs: ['Horse gram (kulthi)', 'Rice'],
    ),
    MealIdea(
      id: 'lobia_rice',
      name: 'Lobia curry with rice',
      needs: ['Lobia (cowpea)', 'Rice'],
    ),
    MealIdea(
      id: 'palak_paneer_roti',
      name: 'Palak paneer with roti',
      needs: ['Palak (spinach)', 'Paneer', 'Wheat roti (chapati)'],
    ),
    MealIdea(
      id: 'ragi_milk',
      name: 'Ragi porridge with milk',
      needs: ['Ragi (finger millet)', 'Boiled milk'],
    ),
    MealIdea(
      id: 'chicken_rice',
      name: 'Chicken curry with rice',
      needs: ['Chicken', 'Rice'],
    ),
    MealIdea(
      id: 'chicken_roti',
      name: 'Chicken curry with roti',
      needs: ['Chicken', 'Wheat roti (chapati)'],
    ),
    MealIdea(
      id: 'rohu_rice',
      name: 'Rohu fish curry with rice',
      needs: ['Rohu', 'Rice'],
    ),
    MealIdea(
      id: 'mathi_rice',
      name: 'Sardine (mathi) curry with rice',
      needs: ['Sardine (mathi, tarli)', 'Rice'],
    ),
    MealIdea(
      id: 'bangda_rice',
      name: 'Bangda fish curry with rice',
      needs: ['Indian mackerel (bangda, ayala)', 'Rice'],
    ),
    MealIdea(
      id: 'prawn_rice',
      name: 'Prawn curry with rice',
      needs: ['Prawns', 'Rice'],
    ),
    MealIdea(
      id: 'mutton_roti',
      name: 'Mutton curry with roti',
      needs: ['Goat meat (mutton)', 'Wheat roti (chapati)'],
    ),
    MealIdea(
      id: 'egg_palak',
      name: 'Egg curry with palak and rice',
      needs: ['Egg, fully cooked', 'Palak (spinach)', 'Rice'],
    ),
  ];
}

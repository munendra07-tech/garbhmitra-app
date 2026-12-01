import 'package:flutter/material.dart';

import '../widgets/report_problem_button.dart';

import '../widgets/medical_review_notice.dart';

import '../data/content_translations.dart';
import '../data/food_choices_store.dart';
import '../data/food_content.dart';
import '../l10n/app_localizations.dart';
import 'meal_ideas_screen.dart';
import '../widgets/notice_box.dart';

class FoodScreen extends StatefulWidget {
  const FoodScreen({super.key});

  /// The translated name of a diet choice (also used by My data).
  static String dietName(AppLocalizations t, DietType d) => switch (d) {
    DietType.vegetarian => t.foodDietVegetarian,
    DietType.containsEgg => t.foodDietEggs,
    DietType.nonVegetarian => t.foodDietNonVeg,
    DietType.vegan => t.foodDietVegan,
  };

  @override
  State<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  DietType _diet = DietType.vegetarian;
  final Set<String> _atHome = {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    FoodChoicesStore.load().then((c) {
      if (!mounted) return;
      setState(() {
        _diet = c.diet;
        _atHome
          ..clear()
          ..addAll(c.atHome);
        _loaded = true;
      });
    });
  }

  void _save() {
    FoodChoicesStore.save(FoodChoices(_diet, Set.of(_atHome)));
  }

  static String _groupName(AppLocalizations t, FoodGroup g) => switch (g) {
    FoodGroup.grains => t.foodGroupGrains,
    FoodGroup.pulses => t.foodGroupPulses,
    FoodGroup.greens => t.foodGroupGreens,
    FoodGroup.vegetables => t.foodGroupVegetables,
    FoodGroup.fruits => t.foodGroupFruits,
    FoodGroup.nutsSeeds => t.foodGroupNuts,
    FoodGroup.dairy => t.foodGroupDairy,
    FoodGroup.eggs => t.foodGroupEggs,
    FoodGroup.chicken => t.foodGroupChicken,
    FoodGroup.fish => t.foodGroupFish,
    FoodGroup.meat => t.foodGroupMeat,
  };

  void _toggle(String name, bool? v) {
    setState(() {
      if (v == true) {
        _atHome.add(name);
      } else {
        _atHome.remove(name);
      }
    });
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final items = FoodLibrary.forDiet(_diet);
    final anyDraft = items.any(
      (f) => f.status != FoodReviewStatus.clinicallyReviewed,
    );
    final homeCount = items.where((f) => _atHome.contains(f.name)).length;

    final List<Widget> children = [
      const MedicalReviewNotice(),
      Text(
        t.foodDietQuestion,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
      ),
      const SizedBox(height: 8),
      // Four choices; they wrap onto two lines on small phones.
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final d in const [
            DietType.vegetarian,
            DietType.containsEgg,
            DietType.nonVegetarian,
            DietType.vegan,
          ])
            ChoiceChip(
              label: Text(FoodScreen.dietName(t, d)),
              selected: _diet == d,
              onSelected: (_) {
                setState(() => _diet = d);
                _save();
              },
            ),
        ],
      ),
      const SizedBox(height: 16),
    ];

    if (anyDraft) {
      children.add(
        NoticeBox(
          kind: NoticeKind.draft,
          child: Text(
            t.foodDraftNotice,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
      children.add(const SizedBox(height: 8));
    }

    children.add(Text(t.foodTickHelp));
    children.add(const SizedBox(height: 8));
    children.add(
      Row(
        children: [
          Expanded(
            child: Text(
              t.foodAtHomeCount(homeCount),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          if (_atHome.isNotEmpty)
            TextButton(
              onPressed: () {
                setState(() => _atHome.clear());
                _save();
              },
              child: Text(t.foodClearTicks),
            ),
        ],
      ),
    );
    children.add(
      Text(t.foodSavedOnPhone, style: const TextStyle(fontSize: 13)),
    );
    children.add(const SizedBox(height: 8));
    children.add(
      FilledButton.icon(
        icon: const Icon(Icons.restaurant_menu),
        label: Text(t.foodShowMealIdeas),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                MealIdeasScreen(atHome: Set.of(_atHome), diet: _diet),
          ),
        ),
      ),
    );
    children.add(const SizedBox(height: 12));

    // Each food group opens and closes, so the long list stays easy to use.
    for (final group in FoodGroup.values) {
      final groupItems = items.where((f) => f.group == group).toList();
      if (groupItems.isEmpty) continue;
      final ticked = groupItems.where((f) => _atHome.contains(f.name)).length;
      final note = FoodLibrary.groupNotes[group];
      children.add(
        ExpansionTile(
          key: PageStorageKey('food_group_${group.name}'),
          tilePadding: EdgeInsets.zero,
          childrenPadding: EdgeInsets.zero,
          title: Text(
            _groupName(t, group),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          subtitle: ticked == 0 ? null : Text(t.foodGroupAtHome(ticked)),
          children: [
            if (note != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: NoticeBox(
                  kind: NoticeKind.calm,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(contentText(context, note.text)),
                      const SizedBox(height: 4),
                      Text(
                        t.foodNoteSource(note.source),
                        style: const TextStyle(fontSize: 12),
                      ),
                      if (note.ogl)
                        Text(
                          t.learnOglAttribution,
                          style: const TextStyle(fontSize: 12),
                        ),
                    ],
                  ),
                ),
              ),
            for (final f in groupItems)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                // Shown translated; saved by the English name.
                title: Text(
                  contentText(context, f.name),
                  style: const TextStyle(fontSize: 16),
                ),
                value: _atHome.contains(f.name),
                onChanged: (v) => _toggle(f.name, v),
              ),
          ],
        ),
      );
    }
    children.add(const SizedBox(height: 12));
    children.add(Text(t.foodListSource, style: const TextStyle(fontSize: 12)));

    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(title: Text(t.foodTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.foodTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...children,
          ReportProblemButton(page: t.foodTitle),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../widgets/report_problem_button.dart';

import '../widgets/medical_review_notice.dart';

import '../data/content_translations.dart';
import '../data/food_content.dart';
import '../l10n/app_localizations.dart';
import '../logic/meal_matcher.dart';
import '../widgets/notice_box.dart';

/// Shows simple meal ideas that can be made from the foods the user
/// ticked as "at home". Ideas are draft and are not a diet plan.
class MealIdeasScreen extends StatelessWidget {
  final Set<String> atHome;
  final DietType diet;

  const MealIdeasScreen({super.key, required this.atHome, required this.diet});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final matches = matchMeals(atHome: atHome, diet: diet);

    final List<Widget> children = [
      const MedicalReviewNotice(),
      NoticeBox(
        kind: NoticeKind.draft,
        child: Text(
          t.mealDraftNotice,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      const SizedBox(height: 16),
      Text(
        t.mealReadyHeading,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 4),
    ];

    if (matches.ready.isEmpty) {
      children.add(Text(t.mealNoMatch));
    } else {
      for (final idea in matches.ready) {
        children.add(
          Card(
            child: ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: Text(
                contentText(context, idea.name),
                style: const TextStyle(fontSize: 16),
              ),
              subtitle: Text(
                t.mealUses(
                  idea.needs.map((n) => contentText(context, n)).join(', '),
                ),
              ),
            ),
          ),
        );
      }
    }

    if (matches.almost.isNotEmpty) {
      children.add(const SizedBox(height: 16));
      children.add(
        Text(
          t.mealAlmostHeading,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      );
      children.add(const SizedBox(height: 4));
      for (final a in matches.almost) {
        children.add(
          Card(
            child: ListTile(
              leading: const Icon(Icons.add_shopping_cart_outlined),
              title: Text(
                contentText(context, a.idea.name),
                style: const TextStyle(fontSize: 16),
              ),
              subtitle: Text(t.mealMissing(contentText(context, a.missing))),
            ),
          ),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.mealTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...children,
          ReportProblemButton(page: t.mealTitle),
        ],
      ),
    );
  }
}

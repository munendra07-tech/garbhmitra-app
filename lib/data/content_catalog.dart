// Every piece of English content text in lib/data that is shown to users
// and can be translated (Learn topics, food names, safety notes, meal
// ideas, week text, warning messages, hospital bag items).
//
// Source names (citations) are not included: they stay as published.
// docs/translations/content_english.json is a copy of this list for the
// translation sheets; a test keeps it up to date.

import 'food_content.dart';
import 'hospital_bag.dart';
import 'learn_content.dart';
import 'meal_ideas.dart';
import 'warning_content.dart';
import 'week_content.dart';

class ContentItem {
  /// Where the text appears (for translators).
  final String where;
  final String english;
  const ContentItem(this.where, this.english);
}

class ContentCatalog {
  static List<ContentItem> items() {
    final out = <ContentItem>[];
    final seen = <String>{};
    void add(String where, String text) {
      final t = text.trim();
      if (t.isEmpty || !seen.add(t)) return;
      out.add(ContentItem(where, t));
    }

    for (final topic in LearnLibrary.topics) {
      add('Learn: topic title', topic.title);
      add('Learn: ${topic.title}', topic.body);
      for (final s in topic.sections) {
        add('Learn: ${topic.title}: heading', s.heading);
        for (final p in s.points) {
          add('Learn: ${topic.title}: ${s.heading}', p.text);
        }
      }
    }
    for (final f in FoodLibrary.items) {
      add('Food name (${f.group.name})', f.name);
    }
    for (final n in FoodLibrary.groupNotes.entries) {
      add('Food safety note (${n.key.name})', n.value.text);
    }
    for (final m in MealIdeaLibrary.ideas) {
      add('Meal idea', m.name);
    }
    for (final w in ContentLibrary.entries) {
      add('Pregnancy timeline: week title', w.title);
      add('Pregnancy timeline: week text', w.body);
    }
    add('Warning signs: emergency message', WarningContent.emergencyMessage);
    add('Warning signs: list not added yet', WarningContent.emptyListMessage);
    for (final s in WarningContent.reviewedSymptoms) {
      add('Warning signs: symptom', s);
    }
    for (final b in HospitalBagContent.suggestions) {
      add('Hospital bag item (${b.group.name})', b.text);
    }
    return out;
  }
}

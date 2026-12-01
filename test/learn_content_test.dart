import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/learn_content.dart';

void main() {
  test('topic ids are unique and titles are not empty', () {
    final ids = LearnLibrary.topics.map((t) => t.id).toList();
    expect(ids.toSet().length, ids.length);
    expect(LearnLibrary.topics.every((t) => t.title.trim().isNotEmpty), isTrue);
  });

  test('an unknown id returns null', () {
    expect(LearnLibrary.byId('does-not-exist'), isNull);
  });

  test('a known id returns its topic', () {
    expect(LearnLibrary.byId('sleep')?.title, 'Sleep and rest');
  });

  test('reviewed topics must have source, reviewer and review date', () {
    for (final t in LearnLibrary.topics) {
      if (t.status == LearnReviewStatus.clinicallyReviewed) {
        expect(
          t.source.startsWith('None'),
          isFalse,
          reason: '${t.id} has a placeholder source',
        );
        expect(t.reviewedBy, isNotNull, reason: '${t.id} reviewer');
        expect(t.reviewedOn, isNotNull, reason: '${t.id} date');
      }
    }
  });

  test('drafted topics have content, every point has known sources', () {
    for (final id in ['movement', 'sleep']) {
      final topic = LearnLibrary.byId(id)!;
      expect(topic.sections, isNotEmpty, reason: id);
      for (final s in topic.sections) {
        expect(s.points, isNotEmpty, reason: '$id: ${s.heading}');
        for (final p in s.points) {
          expect(p.sourceIds, isNotEmpty, reason: p.text);
          for (final sid in p.sourceIds) {
            expect(
              LearnLibrary.sources.containsKey(sid),
              isTrue,
              reason: '$sid in "${p.text}"',
            );
          }
        }
      }
    }
  });

  test('every source has a reference and a checked date', () {
    LearnLibrary.sources.forEach((id, s) {
      expect(s.id, id);
      expect(s.label.trim(), isNotEmpty);
      expect(s.reference.trim(), isNotEmpty);
      expect(s.checkedOn.trim(), isNotEmpty);
    });
  });

  test(
    'NHS-based (adapted) points are never credited to the NHS on screen',
    () {
      // NHS terms 3.6(b): adapted content must not be attributed to the NHS.
      for (final s in LearnLibrary.sources.values) {
        expect(RegExp(r'\bNHS\b').hasMatch(s.label), isFalse, reason: s.id);
      }
    },
  );

  test('no universal advice to climb stairs and no promises', () {
    // Project rule (CLAUDE.md 4C) and no health guarantees (section 5).
    final banned = RegExp(
      r'\b(stairs?|guarantee\w*|prevents?|cures?)\b',
      caseSensitive: false,
    );
    for (final topic in LearnLibrary.topics) {
      for (final s in topic.sections) {
        for (final p in s.points) {
          expect(banned.hasMatch(p.text), isFalse, reason: p.text);
        }
      }
    }
  });

  test('movement topic puts the doctor first and says when to stop', () {
    final headings = LearnLibrary.byId('movement')!.sections
        .map((s) => s.heading)
        .toList();
    expect(headings.first, "Your doctor's advice comes first");
    expect(headings, contains('When to stop'));
  });

  test('draft topics never show a reviewer', () {
    for (final t in LearnLibrary.topics) {
      if (t.status == LearnReviewStatus.draft) {
        expect(t.reviewedBy, isNull, reason: '${t.id} is draft');
      }
    }
  });

  test('the work topic gives no legal claims', () {
    final work = LearnLibrary.byId('work')!;
    final legal = RegExp(
      r'\b(entitled|by law|weeks? of (paid )?leave|Act|maternity benefit)\b',
      caseSensitive: false,
    );
    for (final s in work.sections) {
      for (final p in s.points) {
        expect(legal.hasMatch(p.text), isFalse, reason: p.text);
      }
    }
    expect(work.body, contains('ask your employer'));
  });
}

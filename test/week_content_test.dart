import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/week_content.dart';

void main() {
  test('a week with no entry returns null', () {
    expect(ContentLibrary.forWeek(99), isNull);
  });

  test('a week with an entry returns it', () {
    expect(ContentLibrary.forWeek(8)?.week, 8);
  });

  test('reviewed entries must have source, reviewer and review date', () {
    for (final e in ContentLibrary.entries) {
      if (e.status == ReviewStatus.clinicallyReviewed) {
        expect(e.source.isNotEmpty, isTrue, reason: 'week ${e.week} source');
        expect(e.source.startsWith('None'), isFalse,
            reason: 'week ${e.week} has a placeholder source');
        expect(e.reviewedBy, isNotNull, reason: 'week ${e.week} reviewer');
        expect(e.reviewedOn, isNotNull, reason: 'week ${e.week} date');
      }
    }
  });
}
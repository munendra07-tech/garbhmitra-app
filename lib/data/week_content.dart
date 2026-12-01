// Week-by-week pregnancy content.
// IMPORTANT: every entry here is placeholder text until a qualified
// clinician has reviewed it. Do not mark an entry as reviewed unless it
// has a real source, a reviewer's name and a review date.

enum ReviewStatus { draft, clinicallyReviewed }

class WeekContent {
  final int week;
  final String title;
  final String body;
  final String source;
  final String? reviewedBy;
  final String? reviewedOn;
  final ReviewStatus status;

  const WeekContent({
    required this.week,
    required this.title,
    required this.body,
    required this.source,
    this.reviewedBy,
    this.reviewedOn,
    this.status = ReviewStatus.draft,
  });
}

class ContentLibrary {
  static const List<WeekContent> entries = [
    WeekContent(
      week: 8,
      title: 'Week 8',
      body: 'Demo text only. Doctor-reviewed information for this week '
          'will appear here.',
      source: 'None (placeholder)',
    ),
    WeekContent(
      week: 20,
      title: 'Week 20',
      body: 'Demo text only. Doctor-reviewed information for this week '
          'will appear here.',
      source: 'None (placeholder)',
    ),
    WeekContent(
      week: 32,
      title: 'Week 32',
      body: 'Demo text only. Doctor-reviewed information for this week '
          'will appear here.',
      source: 'None (placeholder)',
    ),
  ];

  /// Returns the entry for a week, or null if there is none yet.
  static WeekContent? forWeek(int week) {
    for (final e in entries) {
      if (e.week == week) return e;
    }
    return null;
  }
}
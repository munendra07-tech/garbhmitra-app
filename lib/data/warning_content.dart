// Warning signs content.
// IMPORTANT: the symptom list is intentionally EMPTY until a qualified
// clinician provides and reviews it. Do not add symptoms from memory.
// The emergency number must be verified for each state before release.

enum WarningReviewStatus { draft, clinicallyReviewed }

class WarningContent {
  static const WarningReviewStatus status = WarningReviewStatus.draft;

  static const String emergencyNumber = '112';

  static const String emergencyMessage =
      'If you feel very unwell, or you are worried about yourself or your '
      'baby, do not wait. Go to the nearest hospital or call emergency '
      'services now.';

  /// Doctor-reviewed list of symptoms. Empty until reviewed.
  static const List<String> reviewedSymptoms = [];

  static const String emptyListMessage =
      'The list of warning signs has not been added to this app yet. Please '
      'ask your doctor or health worker which signs you should watch for '
      'in your pregnancy.';
}
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/warning_content.dart';

void main() {
  test('emergency message and number are present', () {
    expect(WarningContent.emergencyMessage.isNotEmpty, isTrue);
    expect(WarningContent.emergencyNumber.isNotEmpty, isTrue);
  });

  test('content stays draft while the symptom list is empty', () {
    if (WarningContent.reviewedSymptoms.isEmpty) {
      expect(WarningContent.status, WarningReviewStatus.draft);
    }
  });

  test('symptoms are never added while content is still draft', () {
    if (WarningContent.status == WarningReviewStatus.draft) {
      expect(WarningContent.reviewedSymptoms, isEmpty);
    }
  });
}
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/logic/journey_stage.dart';
import 'package:garbhmitra/logic/pregnancy_dates.dart';

PregnancyProgress weeks(int w) =>
    PregnancyProgress(status: DatingStatus.ok, weeks: w, days: 0);

void main() {
  test('no date or a date to check shows the seed', () {
    expect(JourneyStages.fromProgress(null), JourneyStage.seed);
    expect(
      JourneyStages.fromProgress(
        const PregnancyProgress(status: DatingStatus.futureDate),
      ),
      JourneyStage.seed,
    );
    expect(
      JourneyStages.fromProgress(
        const PregnancyProgress(status: DatingStatus.tooLongAgo),
      ),
      JourneyStage.seed,
    );
  });

  test('week boundaries pick seed, sprout and bloom', () {
    expect(JourneyStages.fromProgress(weeks(0)), JourneyStage.seed);
    expect(JourneyStages.fromProgress(weeks(13)), JourneyStage.seed);
    expect(JourneyStages.fromProgress(weeks(14)), JourneyStage.sprout);
    expect(JourneyStages.fromProgress(weeks(27)), JourneyStage.sprout);
    expect(JourneyStages.fromProgress(weeks(28)), JourneyStage.bloom);
    expect(JourneyStages.fromProgress(weeks(42)), JourneyStage.bloom);
  });

  test('every stage has a picture file', () {
    for (final s in JourneyStage.values) {
      expect(JourneyStages.imageFor(s), endsWith('.webp'));
    }
  });
}

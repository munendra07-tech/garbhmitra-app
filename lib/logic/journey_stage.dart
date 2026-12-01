// Chooses which plant picture the home screen's "Your journey" card shows.
// The plant is only a friendly marker of progress (seed, sprout, bloom). It
// never shows or suggests the baby's size or health.
//
// The week boundaries (before week 14, weeks 14 to 27, week 28 onwards)
// follow the usual way pregnancy is split into three parts. They only pick a
// picture; nothing medical depends on them.

import 'pregnancy_dates.dart';

enum JourneyStage { seed, sprout, bloom }

class JourneyStages {
  static JourneyStage fromProgress(PregnancyProgress? p) {
    // No saved date, or a date that needs checking: start with the seed.
    if (p == null || p.status != DatingStatus.ok || p.weeks == null) {
      return JourneyStage.seed;
    }
    final w = p.weeks!;
    if (w < 14) return JourneyStage.seed;
    if (w < 28) return JourneyStage.sprout;
    return JourneyStage.bloom;
  }

  static String imageFor(JourneyStage s) => switch (s) {
    JourneyStage.seed => 'assets/images/garbhmitra/journey_seed.webp',
    JourneyStage.sprout => 'assets/images/garbhmitra/journey_sprout.webp',
    JourneyStage.bloom => 'assets/images/garbhmitra/journey_bloom.webp',
  };
}

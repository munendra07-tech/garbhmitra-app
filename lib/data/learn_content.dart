// Learn topics.
// IMPORTANT: every topic is DRAFT until a qualified clinician has reviewed
// it. Do not mark a topic as reviewed unless it has a real source, a
// reviewer's name and a review date. Do not add medical statements from
// memory: every point must name the sources it was written from.
//
// Licence rules (checked 10 Nov 2026):
// - Points are written in GarbhMitra's own words; no source text is copied.
// - NHS website content is Open Government Licence v3.0, but its terms
//   (section 3.6(b)) say adapted content must NOT be attributed to the NHS.
//   So NHS-based points show the label "UK public-sector pregnancy advice"
//   plus the standard OGL line; the exact NHS page is kept in `reference`
//   for reviewers only.
// - WHO 2020 guidelines are CC BY-NC-SA 3.0 IGO (non-commercial). If the app
//   ever earns money, re-check or replace the WHO-based points.

enum LearnReviewStatus { draft, clinicallyReviewed }

/// Where a point comes from.
class LearnSource {
  final String id;

  /// Shown in the app.
  final String label;

  /// Full reference for reviewers (title, link, date). Not shown in the app.
  final String reference;

  /// The date Claude/the owner last read the source.
  final String checkedOn;

  /// True when the Open Government Licence attribution line must be shown.
  final bool ogl;

  const LearnSource({
    required this.id,
    required this.label,
    required this.reference,
    required this.checkedOn,
    this.ogl = false,
  });
}

/// One short piece of advice and the sources it was written from.
class LearnPoint {
  final String text;
  final List<String> sourceIds;
  const LearnPoint(this.text, this.sourceIds);
}

class LearnSection {
  final String heading;
  final List<LearnPoint> points;
  const LearnSection(this.heading, this.points);
}

class LearnTopic {
  final String id;
  final String title;
  final String summary;
  final String body;
  final List<LearnSection> sections;
  final String source;
  final String? reviewedBy;
  final String? reviewedOn;
  final LearnReviewStatus status;

  const LearnTopic({
    required this.id,
    required this.title,
    required this.summary,
    required this.body,
    this.sections = const [],
    this.source = 'None (placeholder)',
    this.reviewedBy,
    this.reviewedOn,
    this.status = LearnReviewStatus.draft,
  });

  /// The sources used by this topic's points, in first-used order.
  List<LearnSource> get usedSources {
    final seen = <String>{};
    final out = <LearnSource>[];
    for (final s in sections) {
      for (final p in s.points) {
        for (final id in p.sourceIds) {
          final src = LearnLibrary.sources[id];
          if (src != null && seen.add(src.label)) out.add(src);
        }
      }
    }
    return out;
  }
}

class LearnLibrary {
  /// The language the topics below are written in. Read aloud uses it to
  /// pick the voice. Change it only when the content itself is translated.
  static const String contentLanguage = 'en';

  static const String placeholder =
      'Demo text only. Doctor-reviewed information on this topic will '
      'appear here.';

  static const String _ukPublic = 'UK public-sector pregnancy advice';

  static const Map<String, LearnSource> sources = {
    'who': LearnSource(
      id: 'who',
      label: 'World Health Organization, physical activity guidelines (2020)',
      reference:
          'WHO guidelines on physical activity and sedentary behaviour. '
          'Geneva: World Health Organization; 2020 (licence CC BY-NC-SA 3.0 '
          'IGO). https://www.who.int/publications/i/item/9789240015128 . '
          'Also WHO fact sheet "Physical activity" (dated 4 Nov 2026).',
      checkedOn: '10 Nov 2026',
    ),
    'ukcmo': LearnSource(
      id: 'ukcmo',
      label: 'UK Chief Medical Officers, physical activity in pregnancy (2019)',
      reference:
          'UK Chief Medical Officers. Physical activity for pregnant women: '
          'text of the infographic. gov.uk, updated 16 Jul 2026 (Open '
          'Government Licence v3.0). https://www.gov.uk/government/'
          'publications/physical-activity-guidelines-pregnancy-and-after-'
          'childbirth/physical-activity-for-pregnant-women-text-of-the-'
          'infographic',
      checkedOn: '10 Nov 2026',
      ogl: true,
    ),
    'nhsExercise': LearnSource(
      id: 'nhsExercise',
      label: _ukPublic,
      reference:
          'NHS website, "Exercise in pregnancy", reviewed 24 Sep 2026, next '
          'review 24 Sep 2029. https://www.nhs.uk/pregnancy/keeping-well/'
          'exercise/ (OGL v3.0; adapted, so not credited to the NHS in the '
          'app).',
      checkedOn: '10 Nov 2026',
      ogl: true,
    ),
    'nhsSleep': LearnSource(
      id: 'nhsSleep',
      label: _ukPublic,
      reference:
          'NHS website, "Tiredness and sleep problems in pregnancy", reviewed '
          '11 Mar 2024, next review 11 Mar 2027. https://www.nhs.uk/'
          'pregnancy/related-conditions/common-symptoms/tiredness/ (OGL '
          'v3.0; adapted, so not credited to the NHS in the app).',
      checkedOn: '10 Nov 2026',
      ogl: true,
    ),
    'nhsStillbirth': LearnSource(
      id: 'nhsStillbirth',
      label: _ukPublic,
      reference:
          'NHS website, "Stillbirth: reducing the risk", reviewed 24 Apr '
          '2024, next review 24 Apr 2027. https://www.nhs.uk/conditions/'
          'stillbirth/prevention/ (OGL v3.0; adapted, so not credited to the '
          'NHS in the app).',
      checkedOn: '10 Nov 2026',
      ogl: true,
    ),
    'whoAnc': LearnSource(
      id: 'whoAnc',
      label: 'World Health Organization, antenatal care recommendations (2016)',
      reference:
          'WHO recommendations on antenatal care for a positive pregnancy '
          'experience (2016). News release 7 Nov 2016: https://www.who.int/'
          'news/item/07-11-2016-new-guidelines-on-antenatal-care-for-a-'
          'positive-pregnancy-experience (minimum 8 contacts, first within '
          '12 weeks, one ultrasound before 24 weeks).',
      checkedOn: '10 Nov 2026',
    ),
    'pmsma': LearnSource(
      id: 'pmsma',
      label:
          'Ministry of Health and Family Welfare, India: Pradhan Mantri '
          'Surakshit Matritva Abhiyan (PMSMA)',
      reference:
          'PMSMA, "What is the program", https://pmsma.mohfw.gov.in/i-am/'
          'volunteer/what-is-the-program/ (last updated 17 Jun 2025): free '
          'antenatal check-up on the 9th of every month at designated '
          'government facilities, for women in the 2nd and 3rd trimester.',
      checkedOn: '10 Nov 2026',
    ),
    'mcp': LearnSource(
      id: 'mcp',
      label:
          'Ministry of Health and Family Welfare, India: Mother and Child '
          'Protection Card (2018)',
      reference:
          'MoHFW, Revised India MCP Card (English, 28 May 2018). '
          'https://hbnc-hbyc.mohfw.gov.in/assets/document/Revised India MCP '
          'Card English_(28-05-2018).pdf (blood pressure, blood and urine '
          'tests and weight at each visit). Read via search summary only; '
          'reviewer to confirm against the card.',
      checkedOn: '10 Nov 2026',
    ),
    'ncdc': LearnSource(
      id: 'ncdc',
      label:
          'National Centre for Disease Control, Ministry of Health and Family '
          'Welfare, India: Heat and Pregnancy guidance',
      reference:
          'NCDC (MoHFW, Government of India). Heat and Pregnancy: Guidance '
          'for Healthcare Professionals and Community Health Workers. '
          'https://ncdc.mohfw.gov.in/uploads/pdf/heat25.pdf (no reuse '
          'statement found; points are reworded, not copied).',
      checkedOn: '10 Nov 2026',
    ),
  };

  static const List<LearnTopic> topics = [
    LearnTopic(
      id: 'checkups',
      title: 'Antenatal check-ups',
      summary: 'When to go, free check-ups and what happens',
      body: '',
      source: 'See the sources under each point',
      sections: [
        LearnSection('When to start', [
          LearnPoint(
            'Go for your first check-up as early as you can, ideally in the '
            'first 12 weeks of pregnancy.',
            ['whoAnc'],
          ),
          LearnPoint(
            'The World Health Organization advises at least 8 check-ups '
            'during pregnancy. Follow the plan your doctor or health worker '
            'gives you.',
            ['whoAnc'],
          ),
        ]),
        LearnSection('Free check-ups', [
          LearnPoint(
            'On the 9th of every month, designated government health centres '
            'give a free check-up to women in the 4th to 9th month of '
            'pregnancy. Ask your ASHA or health centre where to go.',
            ['pmsma'],
          ),
        ]),
        LearnSection('At a check-up', [
          LearnPoint(
            'Your blood pressure and weight are usually checked, and your '
            'blood and urine are tested.',
            ['mcp'],
          ),
          LearnPoint('One ultrasound scan before 24 weeks is recommended.', [
            'whoAnc',
          ]),
          LearnPoint(
            'Take your Mother and Child Protection (MCP) card to every '
            'check-up, so your results are written down in one place.',
            ['mcp'],
          ),
        ]),
        LearnSection('Between check-ups', [
          LearnPoint(
            'If something worries you, do not wait for the next check-up. '
            'Get medical help early.',
            ['ncdc'],
          ),
        ]),
      ],
    ),
    LearnTopic(
      id: 'sleep',
      title: 'Sleep and rest',
      summary: 'Sleeping position, rest and sleeping better',
      body: '',
      source: 'See the sources under each point',
      sections: [
        LearnSection('Sleeping position', [
          LearnPoint(
            'From 28 weeks of pregnancy, go to sleep on your side, not on '
            'your back.',
            ['nhsStillbirth', 'nhsSleep'],
          ),
          LearnPoint(
            'Either side is fine. Indian heat-health advice suggests the '
            'left side.',
            ['nhsStillbirth', 'ncdc'],
          ),
          LearnPoint(
            'Research has linked going to sleep on the back late in pregnancy '
            'with a higher chance of stillbirth. This may be because of the '
            'blood flow to the baby.',
            ['nhsStillbirth'],
          ),
          LearnPoint(
            'If you wake up on your back, do not worry. Just turn onto your '
            'side and go back to sleep.',
            ['nhsStillbirth', 'nhsSleep'],
          ),
        ]),
        LearnSection('Getting comfortable', [
          LearnPoint(
            'A pillow under your bump and one between your knees can make '
            'lying on your side more comfortable.',
            ['nhsSleep'],
          ),
        ]),
        LearnSection('Rest', [
          LearnPoint(
            'Feeling tired is common, mostly in the first 12 weeks and late '
            'in pregnancy. Being tired will not harm you or your baby.',
            ['nhsSleep'],
          ),
          LearnPoint(
            'Rest when you can. Sit with your feet up, and accept help from '
            'your family.',
            ['nhsSleep'],
          ),
          LearnPoint(
            'In hot weather, rest more often and stay somewhere cool.',
            ['ncdc'],
          ),
        ]),
        LearnSection('Sleeping better', [
          LearnPoint('Have less tea, coffee and cola in the evening.', [
            'nhsSleep',
          ]),
          LearnPoint(
            'Try not to nap late in the afternoon or evening, so you feel '
            'sleepy at bedtime.',
            ['nhsSleep'],
          ),
          LearnPoint(
            'Relax before bed. Being active during the day can also help you '
            'sleep.',
            ['nhsSleep', 'ukcmo'],
          ),
          LearnPoint(
            'Strange dreams are common in pregnancy. Talking about them with '
            'someone you trust can help.',
            ['nhsSleep'],
          ),
        ]),
        LearnSection('When to talk to someone', [
          LearnPoint(
            'If poor sleep is troubling you, talk to your family, your doctor '
            'or your health worker.',
            ['nhsSleep'],
          ),
          LearnPoint(
            'If you sleep badly and also feel hopeless, or have lost interest '
            'in things you used to enjoy, talk to your doctor. Help is '
            'available.',
            ['nhsSleep'],
          ),
        ]),
      ],
    ),
    LearnTopic(
      id: 'movement',
      title: 'Staying active',
      summary: 'How much, ideas, and staying safe',
      body: '',
      source: 'See the sources under each point',
      sections: [
        LearnSection("Your doctor's advice comes first", [
          LearnPoint(
            'If you have a health problem, or your doctor or health worker '
            'has told you to rest or limit activity, follow their advice. '
            'Ask them what is safe for you.',
            ['nhsExercise', 'ukcmo'],
          ),
          LearnPoint(
            'The points below are for women with a healthy pregnancy.',
            ['who'],
          ),
        ]),
        LearnSection('Why stay active', [
          LearnPoint(
            'Being active is linked with better sleep, mood and fitness, and '
            'with a lower chance of diabetes and high blood pressure in '
            'pregnancy.',
            ['ukcmo', 'who', 'nhsExercise'],
          ),
          LearnPoint(
            'Studies have not found harm to mother or baby from moderate '
            'activity.',
            ['ukcmo', 'who'],
          ),
        ]),
        LearnSection('How much', [
          LearnPoint(
            'Aim for about 150 minutes of moderate activity each week, for '
            'example 30 minutes on 5 days. You can split it into shorter '
            'times across the day.',
            ['who', 'ukcmo', 'nhsExercise'],
          ),
          LearnPoint(
            'Moderate means you breathe faster and feel warmer, but you can '
            'still talk.',
            ['nhsExercise'],
          ),
          LearnPoint(
            'Twice a week, also do something that works your muscles, such '
            'as carrying shopping bags or yoga.',
            ['ukcmo', 'nhsExercise'],
          ),
          LearnPoint(
            'If 150 minutes is too much, do what you can. Every minute '
            'counts.',
            ['ukcmo', 'nhsExercise'],
          ),
        ]),
        LearnSection('Getting started', [
          LearnPoint(
            'If you were not active before, start slowly, for example 10 '
            'minutes a day, and build up bit by bit.',
            ['nhsExercise', 'ukcmo'],
          ),
          LearnPoint(
            'If you were already active, you can usually carry on. Tell your '
            'doctor what you do.',
            ['ukcmo', 'who'],
          ),
          LearnPoint(
            'Do not start a new hard activity, such as running, while you '
            'are pregnant.',
            ['nhsExercise'],
          ),
        ]),
        LearnSection('Ideas that need no gym', [
          LearnPoint('Walking: at home, at work or when you go out.', [
            'ukcmo',
            'nhsExercise',
          ]),
          LearnPoint('Dancing, cycling and swimming also count.', [
            'ukcmo',
            'nhsExercise',
          ]),
          LearnPoint(
            'Yoga. If you join a class, tell the teacher you are pregnant.',
            ['ukcmo', 'nhsExercise'],
          ),
          LearnPoint('Everyday tasks such as carrying shopping count too.', [
            'ukcmo',
            'nhsExercise',
          ]),
        ]),
        LearnSection('Stay safe', [
          LearnPoint(
            'Avoid activities where you could fall or be hit on the tummy, '
            'such as contact sports.',
            ['nhsExercise', 'ukcmo'],
          ),
          LearnPoint(
            'Do not exercise on an empty stomach. It can make you feel faint.',
            ['nhsExercise'],
          ),
          LearnPoint(
            'Drink water, and wear light clothes so you do not get too hot.',
            ['nhsExercise'],
          ),
          LearnPoint(
            'Later in pregnancy, do not lie flat on your back for more than a '
            'few minutes while exercising. It can make you dizzy.',
            ['nhsExercise'],
          ),
          LearnPoint(
            'As your bump grows, gentler activity such as walking may feel '
            'better. Listen to your body.',
            ['nhsExercise', 'ukcmo'],
          ),
        ]),
        LearnSection('In hot weather', [
          LearnPoint(
            'Avoid the hottest part of the day. Stay in cool, shaded or airy '
            'places.',
            ['ncdc'],
          ),
          LearnPoint(
            'Cut down on hard work, rest more often and drink water often.',
            ['ncdc'],
          ),
        ]),
        LearnSection('When to stop', [
          LearnPoint('Stop if you feel unwell, too hot or uncomfortable.', [
            'nhsExercise',
          ]),
          LearnPoint(
            'In hot weather, get medical help quickly if you feel dizzy, have '
            'a headache, or feel the baby moving less than usual.',
            ['ncdc'],
          ),
          LearnPoint('In an emergency, call 112.', ['ncdc']),
        ]),
      ],
    ),
    LearnTopic(
      id: 'work',
      title: 'Pregnancy and work',
      summary: 'Rest, heat and check-ups while working',
      // Legal rights are NOT covered: they depend on the workplace and must
      // be checked separately (CLAUDE.md section 4G).
      body:
          'These are practical tips only. Rules on leave and benefits depend '
          'on where you work, so ask your employer or a trusted adviser.',
      source: 'See the sources under each point',
      sections: [
        LearnSection('During the working day', [
          LearnPoint(
            'Take short breaks to rest. Sit with your feet up when you can.',
            ['nhsSleep'],
          ),
          LearnPoint(
            'Keep water with you and drink often, especially when it is hot.',
            ['ncdc', 'nhsExercise'],
          ),
          LearnPoint('Accept help from family and others with work at home.', [
            'nhsSleep',
          ]),
        ]),
        LearnSection('Hard or outdoor work', [
          LearnPoint(
            'If your work is hard or in the heat, cut down on heavy work and '
            'rest more often.',
            ['ncdc'],
          ),
          LearnPoint(
            'If you can, avoid working in the hottest part of the day, and '
            'stay in shade or airy places.',
            ['ncdc'],
          ),
        ]),
        LearnSection('Check-ups', [
          LearnPoint(
            'Plan time for your check-ups. Free check-ups are held at '
            'designated government health centres on the 9th of every month.',
            ['pmsma'],
          ),
        ]),
        LearnSection('When to stop', [
          LearnPoint(
            'Stop and rest if you feel unwell, too hot or uncomfortable.',
            ['nhsExercise'],
          ),
          LearnPoint(
            'In hot weather, get medical help quickly if you feel dizzy, have '
            'a headache, or feel the baby moving less than usual.',
            ['ncdc'],
          ),
        ]),
      ],
    ),
    LearnTopic(
      id: 'questions',
      title: 'Questions to ask your doctor',
      summary: 'Placeholder topic',
      body: placeholder,
    ),
  ];

  static LearnTopic? byId(String id) {
    for (final t in topics) {
      if (t.id == id) return t;
    }
    return null;
  }
}

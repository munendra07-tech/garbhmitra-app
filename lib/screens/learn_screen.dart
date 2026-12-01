import 'package:flutter/material.dart';

import '../widgets/report_problem_button.dart';

import '../widgets/medical_review_notice.dart';

import '../data/content_translations.dart';
import '../data/learn_content.dart';
import '../l10n/app_localizations.dart';
import '../logic/read_aloud.dart';
import '../widgets/notice_box.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final anyDraft = LearnLibrary.topics.any(
      (x) => x.status != LearnReviewStatus.clinicallyReviewed,
    );

    final List<Widget> children = [const MedicalReviewNotice()];

    if (anyDraft) {
      children.add(
        NoticeBox(
          kind: NoticeKind.draft,
          margin: const EdgeInsets.only(bottom: 12),
          child: Text(
            t.learnDraftNotice,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    for (final topic in LearnLibrary.topics) {
      children.add(
        Card(
          child: ListTile(
            title: Text(
              contentText(context, topic.title),
              style: const TextStyle(fontSize: 18),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LearnTopicScreen(topic: topic),
                ),
              );
            },
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.homeTileLearn)),
      body: ListView(padding: const EdgeInsets.all(16), children: children),
    );
  }
}

/// One Learn topic. Topics with sections show short points, each with the
/// numbers of its sources, and a numbered source list at the end.
class LearnTopicScreen extends StatefulWidget {
  final LearnTopic topic;

  /// The voice used by Read aloud (a fake in tests).
  final SpeechEngine? speech;
  const LearnTopicScreen({super.key, required this.topic, this.speech});

  @override
  State<LearnTopicScreen> createState() => _LearnTopicScreenState();
}

class _LearnTopicScreenState extends State<LearnTopicScreen> {
  late final SpeechEngine _speech = widget.speech ?? PhoneSpeechEngine();
  bool _speaking = false;

  LearnTopic get topic => widget.topic;

  @override
  void dispose() {
    if (_speaking) _speech.stop();
    super.dispose();
  }

  /// The words read aloud, each with its language: screen lines in the
  /// app's language, topic content in the language it is written in
  /// (English until it is translated). Source numbers are left out.
  List<SpokenPart> _spokenParts(AppLocalizations t, String appLanguage) {
    // Translated content is read in the app language; anything not yet
    // translated is read in the language it is written in.
    SpokenPart part(String english) =>
        ContentTranslations.has(appLanguage, english)
        ? SpokenPart(
            ContentTranslations.text(appLanguage, english),
            appLanguage,
          )
        : SpokenPart(english, LearnLibrary.contentLanguage);
    return [
      if (topic.status != LearnReviewStatus.clinicallyReviewed)
        SpokenPart(t.commonDraftNotReviewed, appLanguage),
      part(topic.title),
      if (topic.body.isNotEmpty) part(topic.body),
      for (final s in topic.sections) ...[
        part(s.heading),
        for (final p in s.points) part(p.text),
      ],
      SpokenPart(t.learnGeneralInfo, appLanguage),
    ];
  }

  Future<void> _toggleReadAloud() async {
    final t = AppLocalizations.of(context);
    if (_speaking) {
      setState(() => _speaking = false);
      await _speech.stop();
      return;
    }
    final appLanguage = Localizations.localeOf(context).languageCode;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _speaking = true);
    for (final chunk in ReadAloud.chunksByLanguage(
      _spokenParts(t, appLanguage),
    )) {
      if (!mounted || !_speaking) return;
      final ok = await _speech.speak(
        chunk.text,
        ReadAloud.languageTag(chunk.language),
      );
      if (!ok) {
        if (mounted && _speaking) {
          messenger.showSnackBar(
            SnackBar(content: Text(t.readAloudUnavailable)),
          );
        }
        break;
      }
    }
    if (mounted) setState(() => _speaking = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final isDraft = topic.status != LearnReviewStatus.clinicallyReviewed;
    final used = topic.usedSources;
    // Source number by label (several ids can share one shown label).
    final numberOf = <String, int>{
      for (var i = 0; i < used.length; i++) used[i].label: i + 1,
    };

    String numbersFor(LearnPoint p) {
      final nums = <int>{};
      for (final id in p.sourceIds) {
        final src = LearnLibrary.sources[id];
        final n = src == null ? null : numberOf[src.label];
        if (n != null) nums.add(n);
      }
      final list = nums.toList()..sort();
      return list.join(', ');
    }

    final List<Widget> children = [
      const MedicalReviewNotice(),
      if (isDraft)
        NoticeBox(
          kind: NoticeKind.draft,
          margin: const EdgeInsets.only(bottom: 12),
          child: Text(
            t.commonDraftNotReviewed,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      if (topic.body.isNotEmpty)
        Text(
          contentText(context, topic.body),
          style: const TextStyle(fontSize: 16),
        ),
    ];

    for (final section in topic.sections) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 6),
          child: Semantics(
            header: true,
            child: Text(
              contentText(context, section.heading),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      );
      for (final point in section.points) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2, right: 8),
                  child: ExcludeSemantics(
                    child: Text('•', style: TextStyle(fontSize: 16)),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contentText(context, point.text),
                        style: const TextStyle(fontSize: 16),
                      ),
                      Text(
                        t.learnPointSources(numbersFor(point)),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }

    children.add(const SizedBox(height: 12));
    if (used.isEmpty) {
      children.add(
        Text(
          t.commonSource(topic.source),
          style: const TextStyle(fontSize: 13),
        ),
      );
    } else {
      children.add(
        Semantics(
          header: true,
          child: Text(
            t.learnSourcesHeading,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      );
      children.add(const SizedBox(height: 4));
      for (var i = 0; i < used.length; i++) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              t.learnSourceLine(i + 1, used[i].label, used[i].checkedOn),
              style: const TextStyle(fontSize: 13),
            ),
          ),
        );
      }
      children.add(const SizedBox(height: 4));
      children.add(Text(t.learnReworded, style: const TextStyle(fontSize: 13)));
      if (used.any((s) => s.ogl)) {
        children.add(
          Text(t.learnOglAttribution, style: const TextStyle(fontSize: 13)),
        );
      }
    }
    if (!isDraft) {
      children.add(
        Text(
          t.commonReviewedBy(topic.reviewedBy ?? '', topic.reviewedOn ?? ''),
          style: const TextStyle(fontSize: 13),
        ),
      );
    }
    children.add(const SizedBox(height: 16));
    children.add(
      Text(
        t.learnGeneralInfo,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(contentText(context, topic.title)),
        actions: [
          IconButton(
            icon: Icon(
              _speaking ? Icons.stop_circle_outlined : Icons.volume_up,
            ),
            tooltip: _speaking ? t.readAloudStop : t.readAloudStart,
            onPressed: _toggleReadAloud,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...children,
          ReportProblemButton(page: contentText(context, topic.title)),
        ],
      ),
    );
  }
}

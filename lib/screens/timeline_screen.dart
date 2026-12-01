import 'package:flutter/material.dart';

import '../widgets/report_problem_button.dart';

import '../widgets/medical_review_notice.dart';

import '../data/content_translations.dart';
import '../data/pregnancy_date_store.dart';
import '../data/week_content.dart';
import '../l10n/app_localizations.dart';
import '../logic/date_text.dart';
import '../logic/pregnancy_dates.dart';
import '../logic/read_aloud.dart';
import '../widgets/listen_button.dart';
import '../widgets/notice_box.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  DateKind _kind = DateKind.lmp;
  DateTime? _picked;
  bool _loading = true;
  bool _loadProblem = false;

  /// True when the date shown is the one saved on the phone.
  bool _hasSaved = false;

  @override
  void initState() {
    super.initState();
    PregnancyDateStore.load().then((r) {
      if (!mounted) return;
      setState(() {
        final rec = r.record;
        if (rec != null) {
          _kind = rec.kind;
          _picked = rec.date;
          _hasSaved = true;
        }
        _loadProblem = r.hadProblem;
        _loading = false;
      });
    });
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _savePicked(DateTime date) async {
    // Read the message now: after the await the screen may be closed.
    final failedText = AppLocalizations.of(context).timelineSaveFailed;
    try {
      await PregnancyDateStore.save(PregnancyDateRecord(_kind, date));
      if (!mounted) return;
      setState(() {
        _hasSaved = true;
        _loadProblem = false;
      });
    } catch (_) {
      _toast(failedText);
    }
  }

  Future<void> _removeSaved() async {
    final t = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.timelineRemoveTitle),
        content: Text(t.timelineRemoveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.timelineRemoveAction),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await PregnancyDateStore.clear();
      if (!mounted) return;
      setState(() {
        _picked = null;
        _hasSaved = false;
        _loadProblem = false;
      });
    } catch (_) {
      _toast(t.timelineRemoveFailed);
    }
  }

  String _fmt(DateTime d) => DateText.date(context, d);

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final result = await showDatePicker(
      context: context,
      initialDate: _picked ?? today,
      firstDate: today.subtract(const Duration(days: 320)),
      lastDate: _kind == DateKind.lmp
          ? today
          : today.add(const Duration(days: 320)),
    );
    if (result == null) return;
    setState(() => _picked = result);
    await _savePicked(result);
  }

  PregnancyProgress? _progress() {
    final d = _picked;
    if (d == null) return null;
    final today = DateTime.now();
    return _kind == DateKind.lmp
        ? PregnancyDates.fromLmp(d, today)
        : PregnancyDates.fromDueDate(d, today);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(t.homeTileTimeline)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final progress = _progress();

    return Scaffold(
      appBar: AppBar(
        title: Text(t.homeTileTimeline),
        actions: [
          ListenButton(
            parts: (t, lang) => [
              SpokenPart(t.homeTileTimeline, lang),
              if (progress != null &&
                  progress.status == DatingStatus.ok &&
                  progress.weeks != null &&
                  progress.days != null) ...[
                SpokenPart(t.homeWeekTitle(progress.weeks!), lang),
                SpokenPart(
                  t.homeWeekDetail(progress.weeks!, progress.days!),
                  lang,
                ),
              ],
              SpokenPart(t.timelineEstimateNotice, lang),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const MedicalReviewNotice(),
          Text(
            t.timelineDateQuestion,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          SegmentedButton<DateKind>(
            segments: [
              ButtonSegment(
                value: DateKind.lmp,
                label: Text(t.timelineKindLmp),
              ),
              ButtonSegment(
                value: DateKind.dueDate,
                label: Text(t.timelineKindDue),
              ),
            ],
            selected: {_kind},
            // Switching type only clears the screen. The saved date stays
            // until a new date is chosen or it is removed.
            onSelectionChanged: (s) => setState(() {
              _kind = s.first;
              _picked = null;
            }),
          ),
          if (_loadProblem) ...[
            const SizedBox(height: 12),
            Text(
              t.timelineUnreadable,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_month),
            label: Text(
              _picked == null
                  ? t.commonChooseDate
                  : t.timelineDateChosen(_fmt(_picked!)),
            ),
          ),
          if (_hasSaved) ...[
            const SizedBox(height: 4),
            // Wrap (not Row) so the button moves to the next line when the
            // phone's text size is large.
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  t.timelineSavedOnPhone,
                  style: const TextStyle(fontSize: 13),
                ),
                TextButton(
                  onPressed: _removeSaved,
                  child: Text(t.timelineRemoveButton),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          if (progress != null) _ResultCard(progress: progress, fmt: _fmt),
          if (progress != null && progress.status == DatingStatus.ok)
            _WeekCard(week: progress.weeks!),
          const SizedBox(height: 16),
          NoticeBox(
            kind: NoticeKind.info,
            child: Text(t.timelineEstimateNotice),
          ),
          ReportProblemButton(page: t.homeTileTimeline),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final PregnancyProgress progress;
  final String Function(DateTime) fmt;
  const _ResultCard({required this.progress, required this.fmt});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    String message;
    switch (progress.status) {
      case DatingStatus.futureDate:
        message = t.timelineFutureDate;
        break;
      case DatingStatus.tooLongAgo:
        message = t.timelineTooLongAgo;
        break;
      case DatingStatus.ok:
        message = t.timelineProgress(
          progress.weeks!,
          progress.days!,
          fmt(progress.dueDate!),
        );
        break;
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(message, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  final int week;
  const _WeekCard({required this.week});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final entry = ContentLibrary.forWeek(week);

    if (entry == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            t.timelineWeekNotAvailable,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    final isDraft = entry.status != ReviewStatus.clinicallyReviewed;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isDraft)
              NoticeBox(
                kind: NoticeKind.draft,
                margin: const EdgeInsets.only(bottom: 12),
                child: Text(
                  t.commonDraftNotReviewed,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            Text(
              contentText(context, entry.title),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              contentText(context, entry.body),
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              t.commonSource(entry.source),
              style: const TextStyle(fontSize: 13),
            ),
            if (!isDraft)
              Text(
                t.commonReviewedBy(
                  entry.reviewedBy ?? '',
                  entry.reviewedOn ?? '',
                ),
                style: const TextStyle(fontSize: 13),
              ),
          ],
        ),
      ),
    );
  }
}

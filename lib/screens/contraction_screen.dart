import 'dart:async';

import 'package:flutter/material.dart';

import '../widgets/medical_review_notice.dart';

import '../data/contraction.dart';
import '../data/warning_content.dart';
import '../l10n/app_localizations.dart';
import '../logic/date_text.dart';
import '../logic/phone_actions.dart';
import '../theme/app_theme.dart';
import '../widgets/notice_box.dart';

/// Contraction timer: one big button records when each contraction starts
/// and ends. Shows how long each lasted and the time since the one before.
/// It never says when to go to hospital.
class ContractionScreen extends StatefulWidget {
  const ContractionScreen({super.key});

  /// "1 min 05 s" style text for a length of time.
  static String duration(AppLocalizations t, Duration d) {
    final m = d.inMinutes;
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return t.contractionsMinSec(m.toString(), s);
  }

  /// The text sent with "Share the times" (times only, newest last).
  static String shareText(
    AppLocalizations t,
    List<Contraction> list,
    String Function(DateTime) formatTime,
  ) {
    final lines = <String>[t.contractionsShareHeader];
    for (var i = 0; i < list.length; i++) {
      final c = list[i];
      if (c.end == null) continue;
      final time = formatTime(c.start);
      final length = duration(t, c.length!);
      lines.add(
        i == 0
            ? t.contractionsShareLineFirst(time, length)
            : t.contractionsShareLine(
                time,
                length,
                duration(t, c.start.difference(list[i - 1].start)),
              ),
      );
    }
    return lines.join('\n');
  }

  @override
  State<ContractionScreen> createState() => _ContractionScreenState();
}

class _ContractionScreenState extends State<ContractionScreen> {
  List<Contraction> _list = [];
  bool _loading = true;
  bool _hadProblem = false;
  Timer? _ticker;
  late AppLocalizations t;

  Contraction? get _running =>
      _list.isNotEmpty && _list.last.end == null ? _list.last : null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    t = AppLocalizations.of(context);
  }

  @override
  void initState() {
    super.initState();
    _load();
    // Redraws the running clock once a second.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _running != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final r = await ContractionStore.load();
    if (!mounted) return;
    setState(() {
      _list = r.entries;
      _hadProblem = r.hadProblem;
      _loading = false;
    });
  }

  Future<void> _save(List<Contraction> updated) async {
    try {
      await ContractionStore.save(updated);
      if (!mounted) return;
      setState(() => _list = updated);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.contractionsSaveFailed)));
    }
  }

  Future<void> _tap() async {
    final now = DateTime.now();
    final running = _running;
    if (running == null) {
      await _save([..._list, Contraction(now)]);
    } else {
      await _save([
        ..._list.sublist(0, _list.length - 1),
        Contraction(running.start, now),
      ]);
    }
  }

  Future<void> _clear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          _hadProblem ? t.commonClearUnreadableTitle : t.contractionsClearTitle,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.commonClear),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ContractionStore.clear();
      await _load();
    } catch (_) {}
  }

  Future<void> _share() async {
    final text = ContractionScreen.shareText(
      t,
      _list,
      (d) => DateText.time(context, d.hour, d.minute),
    );
    final ok = await PhoneActions.share(text);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.familyShareFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final running = _running;
    final done = _list.where((c) => c.end != null).toList();
    final children = <Widget>[
      const MedicalReviewNotice(),
      NoticeBox(
        kind: NoticeKind.info,
        child: Text(t.contractionsNotice(WarningContent.emergencyNumber)),
      ),
      const SizedBox(height: 20),
    ];
    if (_hadProblem) {
      children.addAll([
        NoticeBox(
          kind: NoticeKind.draft,
          child: Text(t.contractionsUnreadable),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: _clear,
            child: Text(t.commonClearUnreadableButton),
          ),
        ),
      ]);
    } else {
      children.addAll([
        Center(
          child: SizedBox(
            width: 240,
            height: 240,
            child: FilledButton(
              style: FilledButton.styleFrom(
                shape: const CircleBorder(),
                backgroundColor: running == null
                    ? AppColors.sageDeep
                    : AppColors.peachDeep,
                padding: const EdgeInsets.all(24),
              ),
              onPressed: _tap,
              child: Text(
                running == null ? t.contractionsStart : t.contractionsStop,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (running != null)
          Center(
            child: Text(
              t.contractionsRunning(
                ContractionScreen.duration(
                  t,
                  DateTime.now().difference(running.start),
                ),
              ),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
          ),
        const SizedBox(height: 16),
      ]);
    }
    if (done.isEmpty && !_hadProblem) {
      children.add(
        EmptyState(icon: Icons.timer_outlined, text: t.contractionsNone),
      );
    } else if (done.isNotEmpty) {
      children.add(
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonalIcon(
              onPressed: _share,
              icon: const Icon(Icons.share),
              label: Text(t.contractionsShare),
            ),
            OutlinedButton.icon(
              onPressed: _clear,
              icon: const Icon(Icons.delete_outline),
              label: Text(t.contractionsClear),
            ),
          ],
        ),
      );
      children.add(const SizedBox(height: 8));
      // Newest first on screen.
      for (var i = _list.length - 1; i >= 0; i--) {
        final c = _list[i];
        if (c.end == null) continue;
        final gap = i > 0
            ? _list[i].start.difference(_list[i - 1].start)
            : null;
        children.add(
          Card(
            child: ListTile(
              title: Text(
                t.contractionsItem(
                  DateText.time(context, c.start.hour, c.start.minute),
                  ContractionScreen.duration(t, c.length!),
                ),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: gap == null
                  ? null
                  : Text(t.contractionsGap(ContractionScreen.duration(t, gap))),
            ),
          ),
        );
      }
    }
    return Scaffold(
      appBar: AppBar(title: Text(t.contractionsTitle)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: children),
    );
  }
}

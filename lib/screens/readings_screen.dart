import 'package:flutter/material.dart';

import '../widgets/medical_review_notice.dart';

import '../data/reading.dart';
import '../data/warning_content.dart';
import '../l10n/app_localizations.dart';
import '../logic/date_text.dart';
import '../logic/reading_text.dart';
import '../widgets/notice_box.dart';
import 'reading_form_screen.dart';

/// "My readings": readings her own doctor asked her to take, saved as she
/// typed them. Never says whether a reading is normal.
class ReadingsScreen extends StatefulWidget {
  const ReadingsScreen({super.key});

  @override
  State<ReadingsScreen> createState() => _ReadingsScreenState();
}

class _ReadingsScreenState extends State<ReadingsScreen> {
  List<Reading> _entries = [];
  bool _loading = true;
  bool _hadProblem = false;
  late AppLocalizations t;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    t = AppLocalizations.of(context);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await ReadingStore.load();
    if (!mounted) return;
    setState(() {
      _entries = r.entries;
      _hadProblem = r.hadProblem;
      _loading = false;
    });
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveAll(List<Reading> updated) async {
    try {
      await ReadingStore.save(updated);
      if (!mounted) return;
      setState(() {
        _entries = [...updated]..sort((a, b) => b.takenAt.compareTo(a.takenAt));
      });
    } catch (_) {
      _toast(t.readingsSaveFailed);
    }
  }

  Future<void> _add() async {
    final r = await Navigator.of(context).push<Reading>(
      MaterialPageRoute(builder: (_) => const ReadingFormScreen()),
    );
    if (r == null || !mounted) return;
    await _saveAll([..._entries, r]);
  }

  Future<bool> _confirm(String title, String? body, String action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _delete(Reading r) async {
    if (!await _confirm(t.readingsDeleteTitle, null, t.commonDelete)) return;
    await _saveAll(_entries.where((e) => e.id != r.id).toList());
  }

  Future<void> _clearUnreadable() async {
    if (!await _confirm(
      t.commonClearUnreadableTitle,
      t.readingsClearUnreadableBody,
      t.commonClear,
    )) {
      return;
    }
    try {
      await ReadingStore.clear();
      await _load();
    } catch (_) {
      _toast(t.commonClearFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      const MedicalReviewNotice(),
      NoticeBox(
        kind: NoticeKind.info,
        child: Text(t.readingsNotice(WarningContent.emergencyNumber)),
      ),
      const SizedBox(height: 16),
    ];
    if (_hadProblem) {
      children.addAll([
        NoticeBox(kind: NoticeKind.draft, child: Text(t.readingsUnreadable)),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: _clearUnreadable,
            child: Text(t.commonClearUnreadableButton),
          ),
        ),
      ]);
    } else {
      children.add(
        FilledButton.icon(
          onPressed: _add,
          icon: const Icon(Icons.add),
          label: Text(t.readingsAdd),
        ),
      );
    }
    children.add(const SizedBox(height: 12));
    if (_entries.isEmpty && !_hadProblem) {
      children.add(
        EmptyState(icon: Icons.monitor_heart_outlined, text: t.readingsNone),
      );
    }
    for (final r in _entries) {
      children.add(
        Card(
          child: ListTile(
            title: Text(
              '${ReadingText.kindName(t, r.kind)}: ${ReadingText.value(t, r)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              [
                DateText.dateTime(context, r.takenAt),
                if (r.note.isNotEmpty) r.note,
              ].join('\n'),
            ),
            trailing: _hadProblem
                ? null
                : IconButton(
                    tooltip: t.commonDelete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(r),
                  ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(t.readingsTitle)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: children),
    );
  }
}

import 'package:flutter/material.dart';

import '../data/doctor_question.dart';
import '../l10n/app_localizations.dart';
import 'text_input_dialog.dart';
import '../widgets/notice_box.dart';

/// A simple list of questions to ask at the next check-up.
/// The app never answers them.
class QuestionsScreen extends StatefulWidget {
  const QuestionsScreen({super.key});

  @override
  State<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends State<QuestionsScreen> {
  List<DoctorQuestion> _entries = [];
  bool _loading = true;
  bool _hadProblem = false;

  /// Screen text in the phone's language. Kept as a field (refreshed when
  /// the language changes) so it is still safe to use after an `await`,
  /// even if the user has left the screen.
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
    final r = await DoctorQuestionStore.load();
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

  Future<void> _saveAll(List<DoctorQuestion> updated) async {
    try {
      await DoctorQuestionStore.save(updated);
      if (!mounted) return;
      setState(() => _entries = updated);
    } catch (_) {
      _toast(t.questionsSaveFailed);
    }
  }

  Future<void> _add() async {
    final result = await showTextInputDialog(
      context,
      title: t.questionsAddTitle,
      hint: t.questionsHint,
      cancelLabel: t.commonCancel,
      saveLabel: t.commonSave,
      maxLength: DoctorQuestion.maxLength,
      minLines: 2,
      maxLines: 5,
    );
    if (result == null || !mounted) return;
    final text = DoctorQuestion.clean(result);
    if (text.isEmpty) return;
    await _saveAll([
      ..._entries,
      DoctorQuestion(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: text,
        createdAt: DateTime.now(),
      ),
    ]);
  }

  Future<void> _setAsked(DoctorQuestion q, bool asked) async {
    await _saveAll([
      for (final x in _entries) x.id == q.id ? x.copyWith(asked: asked) : x,
    ]);
  }

  Future<void> _delete(DoctorQuestion q) async {
    await _saveAll(_entries.where((x) => x.id != q.id).toList());
  }

  Future<void> _clearAsked() async {
    await _saveAll(_entries.where((x) => !x.asked).toList());
  }

  Future<void> _clearUnreadable() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.commonClearUnreadableTitle),
        content: Text(t.questionsClearUnreadableBody),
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
    if (ok != true || !mounted) return;
    try {
      await DoctorQuestionStore.save([]);
      if (!mounted) return;
      setState(() {
        _entries = [];
        _hadProblem = false;
      });
    } catch (_) {
      _toast(t.commonClearFailed);
    }
  }

  Widget _tile(DoctorQuestion q) => Card(
    child: CheckboxListTile(
      value: q.asked,
      onChanged: _hadProblem ? null : (v) => _setAsked(q, v == true),
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(
        q.text,
        style: TextStyle(
          fontSize: 16,
          decoration: q.asked ? TextDecoration.lineThrough : null,
        ),
      ),
      secondary: IconButton(
        tooltip: t.commonDelete,
        icon: const Icon(Icons.delete_outline),
        onPressed: _hadProblem ? null : () => _delete(q),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final toAsk = _entries.where((q) => !q.asked).toList();
    final asked = _entries.where((q) => q.asked).toList();

    final children = <Widget>[
      NoticeBox(kind: NoticeKind.info, child: Text(t.questionsNotice),
      ),
      const SizedBox(height: 16),
    ];

    if (_hadProblem) {
      children.addAll([
        Text(
          t.questionsUnreadableLocked,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        TextButton(
          onPressed: _clearUnreadable,
          child: Text(t.commonClearUnreadableButton),
        ),
        const SizedBox(height: 8),
      ]);
    }

    if (_loading) {
      children.add(const Center(child: CircularProgressIndicator()));
    } else if (_entries.isEmpty) {
      children.add(
        EmptyState(
          icon: Icons.question_answer_outlined,
          text: t.questionsNone,
        ),
      );
    } else {
      children.add(
        Text(
          t.questionsToAsk(toAsk.length),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      );
      children.addAll(toAsk.map(_tile));
      if (asked.isNotEmpty) {
        children.add(const SizedBox(height: 16));
        children.add(
          Row(
            children: [
              Expanded(
                child: Text(
                  t.questionsAsked,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (!_hadProblem)
                TextButton(
                  onPressed: _clearAsked,
                  child: Text(t.questionsClearAsked),
                ),
            ],
          ),
        );
        children.addAll(asked.map(_tile));
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.homeTileQuestions)),
      floatingActionButton: (_loading || _hadProblem)
          ? null
          : FloatingActionButton.extended(
              onPressed: _add,
              icon: const Icon(Icons.add),
              label: Text(t.questionsAdd),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: children,
      ),
    );
  }
}

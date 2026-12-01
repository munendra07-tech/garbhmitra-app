import 'package:flutter/material.dart';

import '../widgets/medical_review_notice.dart';

import '../data/personal_reminder.dart';
import '../l10n/app_localizations.dart';
import '../logic/notification_service.dart';
import 'text_input_dialog.dart';
import '../widgets/notice_box.dart';

/// Daily reminders the user sets for themself: water, a rest break, or
/// their own words. The app never suggests amounts or how often.
class PersonalRemindersScreen extends StatefulWidget {
  const PersonalRemindersScreen({super.key});

  @override
  State<PersonalRemindersScreen> createState() =>
      _PersonalRemindersScreenState();
}

class _PersonalRemindersScreenState extends State<PersonalRemindersScreen> {
  List<PersonalReminder> _entries = [];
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
    final r = await PersonalReminderStore.load();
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

  String _label(PersonalReminder r) {
    switch (r.kind) {
      case PersonalReminderKind.water:
        return t.personalKindWater;
      case PersonalReminderKind.restBreak:
        return t.personalKindBreak;
      case PersonalReminderKind.walk:
        return t.personalKindWalk;
      case PersonalReminderKind.custom:
        return r.label ?? '';
    }
  }

  String _body(PersonalReminder r) {
    switch (r.kind) {
      case PersonalReminderKind.water:
        return t.personalBodyWater;
      case PersonalReminderKind.restBreak:
        return t.personalBodyBreak;
      case PersonalReminderKind.walk:
        return t.personalBodyWalk;
      case PersonalReminderKind.custom:
        return t.personalBodyCustom(r.label ?? '');
    }
  }

  IconData _icon(PersonalReminderKind k) {
    switch (k) {
      case PersonalReminderKind.water:
        return Icons.local_drink_outlined;
      case PersonalReminderKind.restBreak:
        return Icons.self_improvement;
      case PersonalReminderKind.walk:
        return Icons.directions_walk;
      case PersonalReminderKind.custom:
        return Icons.notifications_none;
    }
  }

  String _time(int h, int m) =>
      MaterialLocalizations.of(context)
          .formatTimeOfDay(TimeOfDay(hour: h, minute: m));

  Future<bool> _saveAll(List<PersonalReminder> updated) async {
    try {
      await PersonalReminderStore.save(updated);
      if (!mounted) return false;
      setState(() => _entries = updated);
      return true;
    } catch (_) {
      _toast(t.personalSaveFailed);
      return false;
    }
  }

  Future<bool> _schedule(PersonalReminder r) async {
    final granted = await NotificationService.requestPermission();
    if (!granted) {
      _toast(t.medNotificationsOff);
      return false;
    }
    final ok = await NotificationService.scheduleDailyPersonal(
      id: r.id,
      title: t.personalNotificationTitle,
      body: _body(r),
      hour: r.hour,
      minute: r.minute,
    );
    if (!ok) _toast(t.personalSetFailed);
    return ok;
  }

  Future<String?> _askCustomLabel() async {
    final result = await showTextInputDialog(
      context,
      title: t.personalCustomTitle,
      hint: t.personalCustomHint,
      cancelLabel: t.commonCancel,
      saveLabel: t.commonSave,
      maxLength: PersonalReminder.maxLabelLength,
    );
    if (result == null) return null;
    final cleaned = PersonalReminder.cleanLabel(result);
    return cleaned.isEmpty ? null : cleaned;
  }

  Future<void> _add() async {
    final kind = await showDialog<PersonalReminderKind>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(t.personalChooseKind),
        children: [
          for (final k in PersonalReminderKind.values)
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(k),
              child: Row(
                children: [
                  Icon(_icon(k)),
                  const SizedBox(width: 12),
                  // Expanded lets long labels wrap on narrow phones.
                  Expanded(
                    child: Text(switch (k) {
                      PersonalReminderKind.water => t.personalKindWater,
                      PersonalReminderKind.restBreak => t.personalKindBreak,
                      PersonalReminderKind.walk => t.personalKindWalk,
                      PersonalReminderKind.custom => t.personalKindCustom,
                    }, style: const TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    if (kind == null || !mounted) return;

    String? label;
    if (kind == PersonalReminderKind.custom) {
      label = await _askCustomLabel();
      if (label == null || !mounted) return;
    }

    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 11, minute: 0),
    );
    if (picked == null || !mounted) return;

    final duplicate = _entries.any(
      (r) =>
          r.kind == kind &&
          r.label == label &&
          r.hour == picked.hour &&
          r.minute == picked.minute,
    );
    if (duplicate) {
      _toast(t.medReminderDuplicate);
      return;
    }

    final reminder = PersonalReminder(
      id: PersonalReminder.newId(),
      kind: kind,
      label: label,
      hour: picked.hour,
      minute: picked.minute,
    );
    if (!await _schedule(reminder)) return;
    final saved = await _saveAll([..._entries, reminder]);
    if (!saved) await NotificationService.cancel(reminder.id);
  }

  Future<void> _toggle(PersonalReminder r, bool on) async {
    final list = List<PersonalReminder>.from(_entries);
    final i = list.indexWhere((x) => x.id == r.id);
    if (i < 0) return;
    if (on) {
      if (!await _schedule(r)) return;
      list[i] = r.copyWith(enabled: true);
      if (!await _saveAll(list)) await NotificationService.cancel(r.id);
    } else {
      list[i] = r.copyWith(enabled: false);
      if (await _saveAll(list)) await NotificationService.cancel(r.id);
    }
  }

  Future<void> _delete(PersonalReminder r) async {
    final saved = await _saveAll(_entries.where((x) => x.id != r.id).toList());
    if (saved) await NotificationService.cancel(r.id);
  }

  Future<void> _clearUnreadable() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.commonClearUnreadableTitle),
        content: Text(t.personalClearUnreadableBody),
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
      await NotificationService.cancelAllPersonalReminders();
      await PersonalReminderStore.save([]);
      if (!mounted) return;
      setState(() {
        _entries = [];
        _hadProblem = false;
      });
    } catch (_) {
      _toast(t.commonClearFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sorted = List<PersonalReminder>.from(_entries)
      ..sort(
        (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
      );

    final children = <Widget>[
      NoticeBox(kind: NoticeKind.info, child: Text(t.personalNotice)),
      const SizedBox(height: 16),
    ];

    if (_hadProblem) {
      children.addAll([
        Text(
          t.personalUnreadableLocked,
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
    } else if (sorted.isEmpty) {
      children.add(
        EmptyState(icon: Icons.alarm_add_outlined, text: t.personalNone),
      );
    } else {
      for (final r in sorted) {
        children.add(
          Card(
            child: ListTile(
              leading: Icon(_icon(r.kind)),
              title: Text(_label(r), style: const TextStyle(fontSize: 16)),
              subtitle: Text(_time(r.hour, r.minute)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch(
                    value: r.enabled,
                    onChanged: _hadProblem ? null : (v) => _toggle(r, v),
                  ),
                  IconButton(
                    tooltip: t.commonDelete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: _hadProblem ? null : () => _delete(r),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.homeTilePersonal)),
      floatingActionButton: (_loading || _hadProblem)
          ? null
          : FloatingActionButton.extended(
              onPressed: _add,
              icon: const Icon(Icons.alarm_add),
              label: Text(t.personalAdd),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [const MedicalReviewNotice(), ...children],
      ),
    );
  }
}

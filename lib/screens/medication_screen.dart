import 'package:flutter/material.dart';

import '../widgets/report_problem_button.dart';

import '../widgets/medical_review_notice.dart';
import '../data/medication_entry.dart';
import '../data/medication_store.dart';
import '../data/reminder_entry.dart';
import '../data/reminder_store.dart';
import '../l10n/app_localizations.dart';
import '../logic/date_text.dart';
import '../logic/notification_service.dart';
import '../logic/reminder_text.dart';
import 'medication_form_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/notice_box.dart';

class MedicationScreen extends StatefulWidget {
  const MedicationScreen({super.key});

  @override
  State<MedicationScreen> createState() => _MedicationScreenState();
}

class _MedicationScreenState extends State<MedicationScreen> {
  List<MedicationEntry> _entries = [];
  List<ReminderEntry> _reminders = [];
  bool _loading = true;
  bool _hadProblem = false;
  bool _reminderProblem = false;

  bool get _locked => _hadProblem || _reminderProblem;

  /// Screen text in the phone's language. Kept as a field (refreshed when
  /// the language changes) so it is still safe to use after an `await`,
  /// even if the user has left the screen.
  late AppLocalizations t;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    t = AppLocalizations.of(context);
  }

  /// Schedules a daily medicine reminder with translated, advice-free text.
  Future<bool> _scheduleMed(ReminderEntry r, String medicineName) =>
      NotificationService.schedule(
        reminder: r,
        title: ReminderText.title(t),
        body: ReminderText.body(t, medicineName),
      );

  String _sourceLabel(InfoSource s) {
    switch (s) {
      case InfoSource.copiedFromPrescription:
        return t.medSourceShortPrescription;
      case InfoSource.toldByDoctor:
        return t.medSourceShortDoctor;
      case InfoSource.other:
        return t.medSourceOther;
    }
  }

  String _fmt(DateTime d) => DateText.date(context, d);

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _load() async {
    final meds = await MedicationStore.load();
    final rems = await ReminderStore.load();
    if (!mounted) return;
    setState(() {
      _entries = meds.entries;
      _hadProblem = meds.hadProblem;
      _reminders = rems.entries;
      _reminderProblem = rems.hadProblem;
      _loading = false;
    });
  }

  Future<bool> _saveMeds(List<MedicationEntry> updated) async {
    try {
      await MedicationStore.save(updated);
      if (!mounted) return false;
      setState(() => _entries = updated);
      return true;
    } catch (_) {
      _toast(t.medSaveFailed);
      return false;
    }
  }

  Future<bool> _saveReminders(List<ReminderEntry> updated) async {
    try {
      await ReminderStore.save(updated);
      if (!mounted) return false;
      setState(() => _reminders = updated);
      return true;
    } catch (_) {
      _toast(t.medReminderSaveFailed);
      return false;
    }
  }

  Future<void> _openForm([MedicationEntry? existing]) async {
    final result = await Navigator.of(context).push<MedicationEntry>(
      MaterialPageRoute(
        builder: (_) => MedicationFormScreen(existing: existing),
      ),
    );
    if (result == null || !mounted) return;
    final updated = List<MedicationEntry>.from(_entries);
    final index = updated.indexWhere((e) => e.id == result.id);
    if (index >= 0) {
      updated[index] = result;
    } else {
      updated.add(result);
    }
    final ok = await _saveMeds(updated);
    if (!ok || existing == null || existing.name == result.name) return;

    // The name changed, so refresh this medicine's reminders with the new
    // name. Scheduling with the same id replaces the old notification.
    for (final r in _reminders) {
      if (r.medicationId == result.id && r.enabled) {
        await _scheduleMed(r, result.name);
      }
    }
  }

  Future<bool> _confirm(String title, String message, String action) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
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
    return result == true;
  }

  Future<void> _delete(MedicationEntry e) async {
    final ok = await _confirm(
      t.medDeleteTitle,
      t.medDeleteBody(e.name),
      t.commonDelete,
    );
    if (!ok || !mounted) return;

    final saved = await _saveMeds(_entries.where((x) => x.id != e.id).toList());
    if (!saved) return;

    for (final r in _reminders.where((r) => r.medicationId == e.id)) {
      await NotificationService.cancel(r.id);
    }
    await _saveReminders(ReminderEntry.withoutMedication(_reminders, e.id));
  }

  Future<void> _clearUnreadable() async {
    final ok = await _confirm(
      t.commonClearUnreadableTitle,
      t.medClearUnreadableBody,
      t.commonClear,
    );
    if (!ok || !mounted) return;
    try {
      await NotificationService.cancelAllMedicineReminders();
      await MedicationStore.save([]);
      await ReminderStore.save([]);
      if (!mounted) return;
      setState(() {
        _entries = [];
        _reminders = [];
        _hadProblem = false;
        _reminderProblem = false;
      });
    } catch (_) {
      _toast(t.commonClearFailed);
    }
  }

  Future<void> _addReminder(MedicationEntry med) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked == null || !mounted) return;

    final duplicate = _reminders.any(
      (r) =>
          r.medicationId == med.id &&
          r.hour == picked.hour &&
          r.minute == picked.minute,
    );
    if (duplicate) {
      _toast(t.medReminderDuplicate);
      return;
    }

    final granted = await NotificationService.requestPermission();
    if (!mounted) return;
    if (!granted) {
      _toast(t.medNotificationsOff);
      return;
    }

    final reminder = ReminderEntry(
      id: ReminderEntry.newId(),
      medicationId: med.id,
      hour: picked.hour,
      minute: picked.minute,
    );
    final scheduled = await _scheduleMed(reminder, med.name);
    if (!scheduled) {
      _toast(t.medReminderSetFailed);
      return;
    }
    final saved = await _saveReminders([..._reminders, reminder]);
    if (!saved) await NotificationService.cancel(reminder.id);
  }

  Future<void> _toggleReminder(
    ReminderEntry r,
    MedicationEntry med,
    bool turnOn,
  ) async {
    final list = List<ReminderEntry>.from(_reminders);
    final index = list.indexWhere((x) => x.id == r.id);
    if (index < 0) return;

    if (turnOn) {
      final granted = await NotificationService.requestPermission();
      if (!mounted) return;
      if (!granted) {
        _toast(t.medNotificationsOff);
        return;
      }
      final scheduled = await _scheduleMed(r, med.name);
      if (!scheduled) {
        _toast(t.medReminderTurnOnFailed);
        return;
      }
      list[index] = r.copyWith(enabled: true);
      final saved = await _saveReminders(list);
      if (!saved) await NotificationService.cancel(r.id);
    } else {
      list[index] = r.copyWith(enabled: false);
      final saved = await _saveReminders(list);
      if (saved) await NotificationService.cancel(r.id);
    }
  }

  Future<void> _deleteReminder(ReminderEntry r) async {
    final saved = await _saveReminders(
      _reminders.where((x) => x.id != r.id).toList(),
    );
    if (saved) await NotificationService.cancel(r.id);
  }

  Widget _reminderSection(MedicationEntry med) {
    final mine = _reminders.where((r) => r.medicationId == med.id).toList()
      ..sort(
        (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
      );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Text(
          t.medRemindersHeading,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        if (mine.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(t.medNoReminders),
          ),
        for (final r in mine)
          Row(
            children: [
              Expanded(
                child: Text(
                  DateText.time(context, r.hour, r.minute),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              Switch(
                value: r.enabled,
                onChanged: _locked ? null : (v) => _toggleReminder(r, med, v),
              ),
              IconButton(
                tooltip: t.medDeleteReminder,
                onPressed: _locked ? null : () => _deleteReminder(r),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        TextButton.icon(
          onPressed: _locked ? null : () => _addReminder(med),
          icon: const Icon(Icons.alarm_add),
          label: Text(t.medAddReminder),
        ),
      ],
    );
  }

  Widget _entryCard(MedicationEntry e) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    e.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: t.commonEdit,
                  onPressed: _locked ? null : () => _openForm(e),
                  icon: const Icon(Icons.edit),
                ),
                IconButton(
                  tooltip: t.commonDelete,
                  onPressed: _locked ? null : () => _delete(e),
                  icon: const Icon(Icons.delete),
                ),
              ],
            ),
            Text(
              t.medAsWritten,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(e.instructions, style: const TextStyle(fontSize: 16)),
            if (e.reason != null) Text(t.medReasonLine(e.reason!)),
            if (e.prescribedBy != null)
              Text(t.medPrescribedByLine(e.prescribedBy!)),
            const SizedBox(height: 4),
            Text(
              t.commonSource(_sourceLabel(e.source)),
              style: const TextStyle(fontSize: 13),
            ),
            Text(
              e.lastCheckedWithDoctor == null
                  ? t.medNotChecked
                  : t.medLastChecked(_fmt(e.lastCheckedWithDoctor!)),
              style: const TextStyle(fontSize: 13),
            ),
            _reminderSection(e),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = [
      const MedicalReviewNotice(),
      NoticeBox(
        kind: NoticeKind.info,
        child: Text(
          t.medSafetyNotice,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      const SizedBox(height: 8),
      NoticeBox(kind: NoticeKind.calm, child: Text(t.medRemindersNotice)),
      const SizedBox(height: 16),
    ];

    if (_locked) {
      children.add(
        Card(
          color: AppColors.dangerBg,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.medUnreadableLocked),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _clearUnreadable,
                  child: Text(t.commonClearUnreadableButton),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_loading) {
      children.add(const Center(child: CircularProgressIndicator()));
    } else if (_entries.isEmpty) {
      children.add(
        EmptyState(icon: Icons.medication_outlined, text: t.medNone),
      );
    } else {
      children.addAll(_entries.map(_entryCard));
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.homeTileMedication)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...children,
          ReportProblemButton(page: t.homeTileMedication),
        ],
      ),
      floatingActionButton: (_loading || _locked)
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: Text(t.medAddMedicine),
            ),
    );
  }
}

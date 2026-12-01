import 'package:flutter/material.dart';

import '../widgets/medical_review_notice.dart';

import '../data/appointment.dart';
import '../data/appointment_store.dart';
import '../l10n/app_localizations.dart';
import '../logic/appointment_reminder_logic.dart';
import '../logic/date_text.dart';
import '../logic/notification_service.dart';
import 'appointment_form_screen.dart';
import '../widgets/notice_box.dart';

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key});

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  List<Appointment> _entries = [];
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

  String _reminderLabel(AppointmentReminder r) {
    switch (r) {
      case AppointmentReminder.none:
        return t.apptNoReminder;
      case AppointmentReminder.dayBefore:
        return t.apptListReminderDayBefore;
      case AppointmentReminder.hourBefore:
        return t.apptListReminderHourBefore;
    }
  }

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
    final r = await AppointmentStore.load();
    if (!mounted) return;
    setState(() {
      _entries = r.entries;
      _hadProblem = r.hadProblem;
      _loading = false;
    });
  }

  Future<bool> _saveAll(List<Appointment> updated) async {
    try {
      await AppointmentStore.save(updated);
      if (!mounted) return false;
      setState(() => _entries = updated);
      return true;
    } catch (_) {
      _toast(t.apptSaveFailed);
      return false;
    }
  }

  /// Sets (or removes) the reminder for [a]. Shows a message if it could
  /// not be set. The appointment itself is already saved.
  Future<void> _applyReminder(Appointment a) async {
    // Build the text first, while the screen is certainly still open.
    final title = AppointmentReminderLogic.title(t);
    final body = AppointmentReminderLogic.body(
      t,
      a,
      DateText.dateTime(context, a.when),
    );
    await NotificationService.cancel(a.notificationId);
    final at = AppointmentReminderLogic.reminderTime(a, DateTime.now());
    if (at == null) return;

    final granted = await NotificationService.requestPermission();
    if (!granted) {
      _toast(t.apptSavedNotificationsOff);
      return;
    }
    final ok = await NotificationService.scheduleOnce(
      id: a.notificationId,
      title: title,
      body: body,
      when: at,
    );
    if (!ok) _toast(t.apptSavedReminderFailed);
  }

  Future<void> _openForm([Appointment? existing]) async {
    final result = await Navigator.of(context).push<Appointment>(
      MaterialPageRoute(
        builder: (_) => AppointmentFormScreen(existing: existing),
      ),
    );
    if (result == null || !mounted) return;
    final updated = List<Appointment>.from(_entries);
    final index = updated.indexWhere((e) => e.id == result.id);
    if (index >= 0) {
      updated[index] = result;
    } else {
      updated.add(result);
    }
    if (await _saveAll(updated)) await _applyReminder(result);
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

  Future<void> _delete(Appointment a) async {
    final ok = await _confirm(
      t.apptDeleteTitle,
      t.apptDeleteBody(a.title),
      t.commonDelete,
    );
    if (!ok || !mounted) return;
    final saved = await _saveAll(_entries.where((x) => x.id != a.id).toList());
    if (saved) await NotificationService.cancel(a.notificationId);
  }

  Future<void> _clearUnreadable() async {
    final ok = await _confirm(
      t.commonClearUnreadableTitle,
      t.apptClearUnreadableBody,
      t.commonClear,
    );
    if (!ok || !mounted) return;
    try {
      await NotificationService.cancelAllAppointmentReminders();
      await AppointmentStore.save([]);
      if (!mounted) return;
      setState(() {
        _entries = [];
        _hadProblem = false;
      });
    } catch (_) {
      _toast(t.commonClearFailed);
    }
  }

  Widget _card(Appointment a, {required bool past}) {
    final lines = <String>[
      DateText.dateTime(context, a.when),
      if (a.place != null) a.place!,
      if (!past) _reminderLabel(a.reminder),
    ];
    return Card(
      child: ListTile(
        leading: Icon(past ? Icons.event_available : Icons.event),
        title: Text(a.title, style: const TextStyle(fontSize: 16)),
        subtitle: Text(lines.join('\n')),
        isThreeLine: lines.length > 1,
        onTap: _hadProblem ? null : () => _openForm(a),
        trailing: _hadProblem
            ? null
            : IconButton(
                tooltip: t.commonDelete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _delete(a),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(t.homeTileAppointments)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final upcoming =
        _entries.where((a) => !a.when.isBefore(startOfToday)).toList()
          ..sort((a, b) => a.when.compareTo(b.when));
    final past = _entries.where((a) => a.when.isBefore(startOfToday)).toList()
      ..sort((a, b) => b.when.compareTo(a.when));

    final children = <Widget>[
      NoticeBox(kind: NoticeKind.info, child: Text(t.apptIntro)),
      const SizedBox(height: 16),
    ];

    if (_hadProblem) {
      children.addAll([
        Text(
          t.apptUnreadableLocked,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        TextButton(
          onPressed: _clearUnreadable,
          child: Text(t.commonClearUnreadableButton),
        ),
        const SizedBox(height: 8),
      ]);
    }

    children.add(
      Text(
        t.apptUpcoming,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
    if (upcoming.isEmpty) {
      children.add(
        EmptyState(icon: Icons.event_available, text: t.apptNoneUpcoming),
      );
    } else {
      children.addAll(upcoming.map((a) => _card(a, past: false)));
    }

    if (past.isNotEmpty) {
      children.add(const SizedBox(height: 16));
      children.add(
        Text(
          t.apptPast,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      );
      children.addAll(past.map((a) => _card(a, past: true)));
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.homeTileAppointments)),
      floatingActionButton: _hadProblem
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: Text(t.commonAdd),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [const MedicalReviewNotice(), ...children],
      ),
    );
  }
}

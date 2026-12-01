import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/appointment.dart';
import '../data/appointment_store.dart';
import '../data/personal_reminder.dart';
import '../data/pregnancy_date_store.dart';
import '../data/work_mode.dart';
import '../l10n/app_localizations.dart';
import '../logic/date_text.dart';
import '../logic/notification_service.dart';
import '../logic/pregnancy_dates.dart';
import '../logic/read_aloud.dart';
import '../logic/work_scheduling.dart';
import '../widgets/listen_button.dart';
import '../widgets/medical_review_notice.dart';
import '../widgets/notice_box.dart';
import 'appointment_screen.dart';

/// A separate option for women who work: she chooses her working days, and
/// water, break and walk reminders ring only on those days. Her pregnancy
/// week and upcoming appointments are shown beside them. The app gives no
/// advice about workload, leave or workplace rights.
class WorkModeScreen extends StatefulWidget {
  const WorkModeScreen({super.key});

  @override
  State<WorkModeScreen> createState() => _WorkModeScreenState();
}

class _WorkModeScreenState extends State<WorkModeScreen> {
  late AppLocalizations t;
  bool _loading = true;
  bool _problem = false;
  WorkMode _mode = const WorkMode();
  PregnancyProgress? _progress;
  List<Appointment> _appointments = [];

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
    final work = await WorkModeStore.load();
    final date = await PregnancyDateStore.load();
    final appts = await AppointmentStore.load();
    if (!mounted) return;
    final now = DateTime.now();
    final rec = date.record;
    PregnancyProgress? progress;
    if (rec != null) {
      progress = rec.kind == DateKind.lmp
          ? PregnancyDates.fromLmp(rec.date, now)
          : PregnancyDates.fromDueDate(rec.date, now);
    }
    final upcoming = appts.entries.where((a) => !a.when.isBefore(now)).toList()
      ..sort((a, b) => a.when.compareTo(b.when));
    setState(() {
      _mode = work.mode;
      _problem = work.hadProblem;
      _progress = progress;
      _appointments = upcoming.take(3).toList();
      _loading = false;
    });
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String _kindLabel(PersonalReminderKind k) => switch (k) {
    PersonalReminderKind.water => t.personalKindWater,
    PersonalReminderKind.restBreak => t.personalKindBreak,
    PersonalReminderKind.walk => t.personalKindWalk,
    PersonalReminderKind.custom => '',
  };

  String _kindBody(PersonalReminderKind k) => switch (k) {
    PersonalReminderKind.water => t.personalBodyWater,
    PersonalReminderKind.restBreak => t.personalBodyBreak,
    PersonalReminderKind.walk => t.personalBodyWalk,
    PersonalReminderKind.custom => '',
  };

  IconData _icon(PersonalReminderKind k) => switch (k) {
    PersonalReminderKind.water => Icons.local_drink_outlined,
    PersonalReminderKind.restBreak => Icons.self_improvement,
    PersonalReminderKind.walk => Icons.directions_walk,
    PersonalReminderKind.custom => Icons.notifications_none,
  };

  /// Short weekday name in the app's language (1 = Monday ... 7 = Sunday).
  String _dayName(int weekday) => DateFormat.E(
    Localizations.localeOf(context).toString(),
  ).format(DateTime(2024, 1, weekday)); // 1 Jan 2024 was a Monday.

  Future<bool> _persist(WorkMode m) async {
    try {
      await WorkModeStore.save(m);
      if (!mounted) return true;
      setState(() => _mode = m);
      return true;
    } catch (_) {
      _toast(t.workSaveFailed);
      return false;
    }
  }

  Future<bool> _setOnDays(Iterable<WorkReminder> rs, Set<int> days) async {
    for (final r in rs) {
      final ok = await WorkScheduling.schedule(
        r,
        days,
        title: t.personalNotificationTitle,
        body: _kindBody(r.kind),
      );
      if (!ok) return false;
    }
    return true;
  }

  Future<void> _toggleDay(int day, bool on) async {
    final days = {..._mode.days};
    on ? days.add(day) : days.remove(day);
    final active = _mode.reminders.where((r) => r.enabled).toList();
    if (days.isEmpty && active.isNotEmpty) {
      _toast(t.workNoDays);
      return;
    }
    final next = WorkMode(days: days, reminders: _mode.reminders);
    if (active.isEmpty) {
      await _persist(next);
      return;
    }
    for (final r in active) {
      await WorkScheduling.cancelReminder(r);
    }
    var ok = await _setOnDays(active, days);
    if (ok) ok = await _persist(next);
    if (!ok) {
      // Put the earlier days back so nothing is half changed.
      for (final r in active) {
        await WorkScheduling.cancelReminder(r);
      }
      await _setOnDays(active, _mode.days);
      _toast(t.personalSetFailed);
    }
  }

  Future<void> _add() async {
    if (_mode.days.isEmpty) {
      _toast(t.workNoDays);
      return;
    }
    final slot = _mode.freeSlot;
    if (slot == null) return;
    final kind = await showDialog<PersonalReminderKind>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(t.personalChooseKind),
        children: [
          for (final k in const [
            PersonalReminderKind.water,
            PersonalReminderKind.restBreak,
            PersonalReminderKind.walk,
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(k),
              child: Row(
                children: [
                  Icon(_icon(k)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _kindLabel(k),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    if (kind == null || !mounted) return;
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 11, minute: 0),
    );
    if (picked == null || !mounted) return;
    if (_mode.reminders.any(
      (r) => r.kind == kind && r.hour == picked.hour && r.minute == picked.minute,
    )) {
      _toast(t.medReminderDuplicate);
      return;
    }
    if (!await WorkScheduling.requestPermission()) {
      _toast(t.medNotificationsOff);
      return;
    }
    final r = WorkReminder(
      slot: slot,
      kind: kind,
      hour: picked.hour,
      minute: picked.minute,
    );
    if (!await _setOnDays([r], _mode.days)) {
      _toast(t.personalSetFailed);
      return;
    }
    final saved = await _persist(
      WorkMode(days: _mode.days, reminders: [..._mode.reminders, r]),
    );
    if (!saved) await WorkScheduling.cancelReminder(r);
  }

  Future<void> _toggle(WorkReminder r, bool on) async {
    final list = [..._mode.reminders];
    final i = list.indexWhere((x) => x.slot == r.slot);
    if (i < 0) return;
    if (on) {
      if (_mode.days.isEmpty) {
        _toast(t.workNoDays);
        return;
      }
      if (!await WorkScheduling.requestPermission()) {
        _toast(t.medNotificationsOff);
        return;
      }
      if (!await _setOnDays([r], _mode.days)) {
        _toast(t.personalSetFailed);
        return;
      }
      list[i] = r.copyWith(enabled: true);
      final saved = await _persist(WorkMode(days: _mode.days, reminders: list));
      if (!saved) await WorkScheduling.cancelReminder(r);
    } else {
      list[i] = r.copyWith(enabled: false);
      if (await _persist(WorkMode(days: _mode.days, reminders: list))) {
        await WorkScheduling.cancelReminder(r);
      }
    }
  }

  Future<void> _delete(WorkReminder r) async {
    final saved = await _persist(
      WorkMode(
        days: _mode.days,
        reminders: _mode.reminders.where((x) => x.slot != r.slot).toList(),
      ),
    );
    if (saved) await WorkScheduling.cancelReminder(r);
  }

  Future<void> _clearUnreadable() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.commonClearUnreadableTitle),
        content: Text(t.workClearUnreadableBody),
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
      await NotificationService.cancelAllWorkReminders();
      await WorkModeStore.save(const WorkMode());
      if (!mounted) return;
      setState(() {
        _mode = const WorkMode();
        _problem = false;
      });
    } catch (_) {
      _toast(t.commonClearFailed);
    }
  }

  String? _weekLine() {
    final p = _progress;
    if (p == null || p.weeks == null || p.days == null) return null;
    return '${t.homeWeekTitle(p.weeks!)} · ${t.homeWeekDetail(p.weeks!, p.days!)}';
  }

  List<SpokenPart> _spoken(AppLocalizations t, String lang) => [
    SpokenPart(t.workTitle, lang),
    if (_weekLine() != null) SpokenPart(_weekLine()!, lang),
    for (final r in _mode.reminders)
      SpokenPart(
        '${_kindLabel(r.kind)}, ${DateText.time(context, r.hour, r.minute)}',
        lang,
      ),
    for (final a in _appointments)
      SpokenPart('${a.title}, ${DateText.dateTime(context, a.when)}', lang),
  ];

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 6),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final sortedReminders = [..._mode.reminders]
      ..sort((a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
    final week = _weekLine();
    return Scaffold(
      appBar: AppBar(
        title: Text(t.workTitle),
        actions: [if (!_loading) ListenButton(parts: _spoken)],
      ),
      floatingActionButton: (_loading || _problem)
          ? null
          : FloatingActionButton.extended(
              onPressed: _add,
              icon: const Icon(Icons.alarm_add),
              label: Text(t.workAdd),
            ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                const MedicalReviewNotice(),
                NoticeBox(kind: NoticeKind.info, child: Text(t.workNotice)),
                if (_problem) ...[
                  const SizedBox(height: 12),
                  Text(
                    t.workUnreadable,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                  TextButton(
                    onPressed: _clearUnreadable,
                    child: Text(t.commonClearUnreadableButton),
                  ),
                ],
                _heading(t.workWeekHeading),
                Text(
                  week ?? t.workNoDate,
                  style: const TextStyle(fontSize: 16),
                ),
                _heading(t.workDaysHeading),
                Text(t.workDaysHint),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var d = 1; d <= 7; d++)
                      FilterChip(
                        label: Text(_dayName(d)),
                        selected: _mode.days.contains(d),
                        onSelected: _problem ? null : (v) => _toggleDay(d, v),
                      ),
                  ],
                ),
                _heading(t.workRemindersHeading),
                if (sortedReminders.isEmpty)
                  EmptyState(icon: Icons.alarm_add_outlined, text: t.workNone),
                for (final r in sortedReminders)
                  Card(
                    child: ListTile(
                      leading: Icon(_icon(r.kind)),
                      title: Text(
                        _kindLabel(r.kind),
                        style: const TextStyle(fontSize: 16),
                      ),
                      subtitle: Text(DateText.time(context, r.hour, r.minute)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            value: r.enabled,
                            onChanged: _problem ? null : (v) => _toggle(r, v),
                          ),
                          IconButton(
                            tooltip: t.commonDelete,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: _problem ? null : () => _delete(r),
                          ),
                        ],
                      ),
                    ),
                  ),
                _heading(t.workAppointmentsHeading),
                if (_appointments.isEmpty) Text(t.workNoAppointments),
                for (final a in _appointments)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.event),
                      title: Text(a.title),
                      subtitle: Text(DateText.dateTime(context, a.when)),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AppointmentScreen(),
                        ),
                      );
                      if (mounted) _load();
                    },
                    child: Text(t.workOpenAppointments),
                  ),
                ),
              ],
            ),
    );
  }
}

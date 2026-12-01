import 'package:flutter/material.dart';

import '../data/appointment.dart';
import '../l10n/app_localizations.dart';
import '../logic/appointment_reminder_logic.dart';
import '../logic/date_text.dart';

class AppointmentFormScreen extends StatefulWidget {
  final Appointment? existing;
  const AppointmentFormScreen({super.key, this.existing});

  @override
  State<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  late final TextEditingController _title;
  late final TextEditingController _place;
  late final TextEditingController _notes;
  DateTime? _date;
  TimeOfDay? _time;
  late AppointmentReminder _reminder;
  String? _error;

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
        return t.apptReminderDayBefore;
      case AppointmentReminder.hourBefore:
        return t.apptReminderHourBefore;
    }
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _place = TextEditingController(text: e?.place ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    if (e != null) {
      _date = DateTime(e.when.year, e.when.month, e.when.day);
      _time = TimeOfDay(hour: e.when.hour, minute: e.when.minute);
    }
    _reminder = e?.reminder ?? AppointmentReminder.dayBefore;
  }

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _notes.dispose();
    super.dispose();
  }

  DateTime? get _when {
    if (_date == null || _time == null) return null;
    return DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final result = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (result != null) setState(() => _date = result);
  }

  Future<void> _pickTime() async {
    final result = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 10, minute: 0),
    );
    if (result != null) setState(() => _time = result);
  }

  String? _optional(TextEditingController c) {
    final text = c.text.trim();
    return text.isEmpty ? null : text;
  }

  Appointment _build(DateTime when) {
    final old = widget.existing;
    return Appointment(
      id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _title.text.trim(),
      when: when,
      place: _optional(_place),
      notes: _optional(_notes),
      reminder: _reminder,
      notificationId: old?.notificationId ?? Appointment.newNotificationId(),
    );
  }

  void _save() {
    final when = _when;
    if (Appointment.validate(title: _title.text, when: when) != null) {
      setState(
        () => _error = _title.text.trim().isEmpty
            ? t.apptErrorTitle
            : t.apptErrorWhen,
      );
      return;
    }
    Navigator.of(context).pop(_build(when!));
  }

  @override
  Widget build(BuildContext context) {
    final when = _when;
    final reminderPassed =
        when != null &&
        _reminder != AppointmentReminder.none &&
        AppointmentReminderLogic.reminderTime(_build(when), DateTime.now()) ==
            null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? t.apptAddTitle : t.apptEditTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _title,
            decoration: InputDecoration(
              labelText: t.apptFieldTitle,
              helperText: t.apptFieldTitleHelp,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    _date == null
                        ? t.commonChooseDate
                        : DateText.date(context, _date!),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.schedule),
                  label: Text(
                    _time == null
                        ? t.commonChooseTime
                        : DateText.time(context, _time!.hour, _time!.minute),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _place,
            decoration: InputDecoration(
              labelText: t.apptFieldPlace,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(
              labelText: t.apptFieldNotes,
              helperText: t.apptFieldNotesHelp,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            t.apptReminderHeading,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final r in AppointmentReminder.values)
                ChoiceChip(
                  label: Text(_reminderLabel(r)),
                  selected: _reminder == r,
                  onSelected: (_) => setState(() => _reminder = r),
                ),
            ],
          ),
          if (reminderPassed) ...[
            const SizedBox(height: 8),
            Text(t.apptReminderPassed),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: Text(t.commonSave)),
        ],
      ),
    );
  }
}

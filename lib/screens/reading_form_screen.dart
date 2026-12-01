import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/medical_review_notice.dart';

import '../data/reading.dart';
import '../l10n/app_localizations.dart';
import '../logic/date_text.dart';
import '../logic/reading_text.dart';

/// Adds one reading. Returns the new [Reading], or null on back.
class ReadingFormScreen extends StatefulWidget {
  const ReadingFormScreen({super.key});

  @override
  State<ReadingFormScreen> createState() => _ReadingFormScreenState();
}

class _ReadingFormScreenState extends State<ReadingFormScreen> {
  ReadingKind _kind = ReadingKind.bloodPressure;
  SugarTiming? _timing;
  DateTime _when = DateTime.now();
  final _a = TextEditingController(); // systolic / sugar / weight / label
  final _b = TextEditingController(); // diastolic / other value
  final _note = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _when,
      firstDate: now.subtract(const Duration(days: 400)),
      lastDate: now,
    );
    if (d == null || !mounted) return;
    setState(() {
      _when = DateTime(d.year, d.month, d.day, _when.hour, _when.minute);
    });
  }

  Future<void> _pickTime() async {
    final tm = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_when),
    );
    if (tm == null || !mounted) return;
    setState(() {
      _when = DateTime(_when.year, _when.month, _when.day, tm.hour, tm.minute);
    });
  }

  void _save() {
    final t = AppLocalizations.of(context);
    final note = _note.text.trim();
    final a = _a.text.trim(), b = _b.text.trim();
    final r = Reading(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      kind: _kind,
      takenAt: _when,
      systolic: _kind == ReadingKind.bloodPressure ? int.tryParse(a) : null,
      diastolic: _kind == ReadingKind.bloodPressure ? int.tryParse(b) : null,
      sugar: _kind == ReadingKind.bloodSugar ? ReadingText.parse(a) : null,
      sugarTiming: _kind == ReadingKind.bloodSugar ? _timing : null,
      weightKg: _kind == ReadingKind.weight ? ReadingText.parse(a) : null,
      label: _kind == ReadingKind.other ? a : null,
      value: _kind == ReadingKind.other ? b : null,
      note: note,
    );
    final problem = Reading.check(r);
    if (problem != null) {
      setState(() {
        _error = switch (problem) {
          ReadingProblem.missing => t.readingsErrorMissing,
          ReadingProblem.checkNumber => t.readingsErrorCheck,
          ReadingProblem.tooLong => t.readingsErrorTooLong,
        };
      });
      return;
    }
    Navigator.of(context).pop(r);
  }

  Widget _numberField(
    TextEditingController c,
    String label, {
    bool decimal = false,
  }) => TextField(
    controller: c,
    keyboardType: TextInputType.numberWithOptions(decimal: decimal),
    inputFormatters: [
      FilteringTextInputFormatter.allow(
        RegExp(decimal ? r'[0-9.,]' : r'[0-9]'),
      ),
      LengthLimitingTextInputFormatter(6),
    ],
    decoration: InputDecoration(labelText: label),
    onChanged: (_) => setState(() => _error = null),
  );

  Widget _textField(TextEditingController c, String label) => TextField(
    controller: c,
    maxLength: Reading.maxTextLength,
    decoration: InputDecoration(labelText: label),
    onChanged: (_) => setState(() => _error = null),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final fields = switch (_kind) {
      ReadingKind.bloodPressure => [
        _numberField(_a, t.readingsSystolic),
        const SizedBox(height: 12),
        _numberField(_b, t.readingsDiastolic),
      ],
      ReadingKind.bloodSugar => [
        _numberField(_a, t.readingsSugarValue, decimal: true),
        const SizedBox(height: 12),
        Text(t.readingsSugarTiming),
        Wrap(
          spacing: 8,
          children: [
            for (final s in SugarTiming.values)
              ChoiceChip(
                label: Text(ReadingText.timingName(t, s)),
                selected: _timing == s,
                onSelected: (_) => setState(() {
                  _timing = s;
                  _error = null;
                }),
              ),
          ],
        ),
      ],
      ReadingKind.weight => [
        _numberField(_a, t.readingsWeightValue, decimal: true),
      ],
      ReadingKind.other => [
        _textField(_a, t.readingsOtherLabel),
        _textField(_b, t.readingsOtherValue),
      ],
    };
    return Scaffold(
      appBar: AppBar(title: Text(t.readingsAdd)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const MedicalReviewNotice(),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final k in ReadingKind.values)
                ChoiceChip(
                  label: Text(ReadingText.kindName(t, k)),
                  selected: _kind == k,
                  onSelected: (_) => setState(() {
                    _kind = k;
                    _a.clear();
                    _b.clear();
                    _timing = null;
                    _error = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 16),
          ...fields,
          const SizedBox(height: 16),
          Text(t.readingsWhen),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(DateText.date(context, _when)),
              ),
              OutlinedButton.icon(
                onPressed: _pickTime,
                icon: const Icon(Icons.schedule),
                label: Text(DateText.time(context, _when.hour, _when.minute)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLength: Reading.maxNoteLength,
            minLines: 1,
            maxLines: 3,
            decoration: InputDecoration(labelText: t.readingsNote),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: Text(t.commonSave)),
        ],
      ),
    );
  }
}

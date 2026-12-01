import 'package:flutter/material.dart';

import '../widgets/medical_review_notice.dart';
import '../data/medication_entry.dart';
import '../l10n/app_localizations.dart';
import '../logic/date_text.dart';
import '../widgets/notice_box.dart';

class MedicationFormScreen extends StatefulWidget {
  final MedicationEntry? existing;
  const MedicationFormScreen({super.key, this.existing});

  @override
  State<MedicationFormScreen> createState() => _MedicationFormScreenState();
}

class _MedicationFormScreenState extends State<MedicationFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _instructions;
  late final TextEditingController _reason;
  late final TextEditingController _prescribedBy;
  late InfoSource _source;
  DateTime? _checked;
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

  String _sourceLabel(InfoSource s) {
    switch (s) {
      case InfoSource.copiedFromPrescription:
        return t.medSourcePrescription;
      case InfoSource.toldByDoctor:
        return t.medSourceDoctor;
      case InfoSource.other:
        return t.medSourceOther;
    }
  }

  String _fmt(DateTime d) => DateText.date(context, d);

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _instructions = TextEditingController(text: e?.instructions ?? '');
    _reason = TextEditingController(text: e?.reason ?? '');
    _prescribedBy = TextEditingController(text: e?.prescribedBy ?? '');
    _source = e?.source ?? InfoSource.copiedFromPrescription;
    _checked = e?.lastCheckedWithDoctor;
  }

  @override
  void dispose() {
    _name.dispose();
    _instructions.dispose();
    _reason.dispose();
    _prescribedBy.dispose();
    super.dispose();
  }

  Future<void> _pickChecked() async {
    final now = DateTime.now();
    final result = await showDatePicker(
      context: context,
      initialDate: _checked ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (result != null) setState(() => _checked = result);
  }

  String? _optional(TextEditingController c) {
    final text = c.text.trim();
    return text.isEmpty ? null : text;
  }

  void _save() {
    final error = MedicationEntry.validate(
      name: _name.text,
      instructions: _instructions.text,
    );
    if (error != null) {
      setState(
        () => _error = _name.text.trim().isEmpty
            ? t.medErrorName
            : t.medErrorInstructions,
      );
      return;
    }
    final old = widget.existing;
    final entry = MedicationEntry(
      id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      instructions: _instructions.text,
      reason: _optional(_reason),
      prescribedBy: _optional(_prescribedBy),
      source: _source,
      lastCheckedWithDoctor: _checked,
      createdAt: old?.createdAt ?? DateTime.now(),
    );
    Navigator.of(context).pop(entry);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? t.medAddMedicine : t.medEditMedicine,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const MedicalReviewNotice(),
          NoticeBox(kind: NoticeKind.info, child: Text(t.medFormNotice)),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            decoration: InputDecoration(
              labelText: t.medFieldName,
              helperText: t.medFieldNameHelp,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _instructions,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(
              labelText: t.medFieldInstructions,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _reason,
            decoration: InputDecoration(
              labelText: t.medFieldReason,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _prescribedBy,
            decoration: InputDecoration(
              labelText: t.medFieldPrescribedBy,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            t.medFieldSource,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final s in InfoSource.values)
                ChoiceChip(
                  label: Text(_sourceLabel(s)),
                  selected: _source == s,
                  onSelected: (_) => setState(() => _source = s),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickChecked,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    _checked == null
                        ? t.medFieldChecked
                        : t.medLastChecked(_fmt(_checked!)),
                  ),
                ),
              ),
              if (_checked != null)
                IconButton(
                  tooltip: t.medClearDate,
                  onPressed: () => setState(() => _checked = null),
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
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

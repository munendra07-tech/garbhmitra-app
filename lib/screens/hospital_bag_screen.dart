import 'package:flutter/material.dart';

import '../widgets/report_problem_button.dart';

import '../widgets/medical_review_notice.dart';

import '../data/content_translations.dart';
import '../data/hospital_bag.dart';
import '../l10n/app_localizations.dart';
import '../widgets/notice_box.dart';
import 'text_input_dialog.dart';

/// A checklist of things to keep ready for the hospital.
class HospitalBagScreen extends StatefulWidget {
  const HospitalBagScreen({super.key});

  @override
  State<HospitalBagScreen> createState() => _HospitalBagScreenState();
}

class _HospitalBagScreenState extends State<HospitalBagScreen> {
  late AppLocalizations t;
  HospitalBag _bag = const HospitalBag();
  bool _loaded = false;
  bool _locked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    t = AppLocalizations.of(context);
  }

  @override
  void initState() {
    super.initState();
    HospitalBagStore.load().then((r) {
      if (!mounted) return;
      setState(() {
        _bag = r.bag;
        _locked = r.hadProblem;
        _loaded = true;
      });
    });
  }

  Future<void> _save(HospitalBag updated) async {
    setState(() => _bag = updated);
    try {
      await HospitalBagStore.save(updated);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.bagSaveFailed)));
    }
  }

  void _toggleSuggestion(String id, bool on) {
    final ticked = Set.of(_bag.ticked);
    on ? ticked.add(id) : ticked.remove(id);
    _save(HospitalBag(ticked: ticked, custom: _bag.custom));
  }

  void _toggleCustom(CustomBagItem item, bool on) {
    _save(
      HospitalBag(
        ticked: _bag.ticked,
        custom: [
          for (final c in _bag.custom)
            if (c.id == item.id) c.copyWith(ticked: on) else c,
        ],
      ),
    );
  }

  Future<void> _addCustom() async {
    final text = await showTextInputDialog(
      context,
      title: t.bagAddTitle,
      hint: t.bagAddHint,
      cancelLabel: t.commonCancel,
      saveLabel: t.commonSave,
      maxLength: CustomBagItem.maxLength,
    );
    final cleaned = text?.trim().replaceAll(RegExp(r'\s+'), ' ') ?? '';
    if (cleaned.isEmpty) return;
    _save(
      HospitalBag(
        ticked: _bag.ticked,
        custom: [
          ..._bag.custom,
          CustomBagItem(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            text: cleaned,
          ),
        ],
      ),
    );
  }

  void _removeCustom(CustomBagItem item) {
    _save(
      HospitalBag(
        ticked: _bag.ticked,
        custom: [
          for (final c in _bag.custom)
            if (c.id != item.id) c,
        ],
      ),
    );
  }

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 4),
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
    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(title: Text(t.bagTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final children = <Widget>[
      NoticeBox(
        kind: NoticeKind.draft,
        margin: const EdgeInsets.only(bottom: 12),
        child: Text(
          t.bagDraftNotice,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      if (_locked)
        NoticeBox(
          kind: NoticeKind.info,
          margin: const EdgeInsets.only(bottom: 12),
          child: Text(t.bagUnreadable),
        ),
      Text(t.bagIntro, style: const TextStyle(fontSize: 16)),
      const SizedBox(height: 8),
      Text(
        t.bagProgress(_bag.tickedCount, _bag.totalCount),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ];

    for (final group in BagGroup.values) {
      children.add(
        _heading(group == BagGroup.mother ? t.bagForYou : t.bagForBaby),
      );
      for (final s in HospitalBagContent.suggestions.where(
        (s) => s.group == group,
      )) {
        children.add(
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(contentText(context, s.text)),
            value: _bag.ticked.contains(s.id),
            onChanged: _locked
                ? null
                : (v) => _toggleSuggestion(s.id, v == true),
          ),
        );
      }
    }

    children.add(_heading(t.bagYourItems));
    if (_bag.custom.isEmpty) children.add(Text(t.bagNoCustom));
    for (final c in _bag.custom) {
      children.add(
        Row(
          children: [
            Expanded(
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(c.text),
                value: c.ticked,
                onChanged: _locked ? null : (v) => _toggleCustom(c, v == true),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: t.bagRemove,
              onPressed: _locked ? null : () => _removeCustom(c),
            ),
          ],
        ),
      );
    }
    children.add(const SizedBox(height: 8));
    children.add(
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: _locked ? null : _addCustom,
          icon: const Icon(Icons.add),
          label: Text(t.bagAdd),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(t.bagTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const MedicalReviewNotice(),
          ...children,
          ReportProblemButton(page: t.bagTitle),
        ],
      ),
    );
  }
}

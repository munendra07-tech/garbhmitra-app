import 'package:flutter/material.dart';

import '../data/anganwadi_content.dart';
import '../data/anganwadi_ration_store.dart';
import '../data/birth_plan.dart';
import '../l10n/app_localizations.dart';
import '../logic/phone_actions.dart';
import '../logic/read_aloud.dart';
import '../widgets/listen_button.dart';
import '../widgets/medical_review_notice.dart';
import '../widgets/notice_box.dart';
import '../widgets/telangana_centre_finder.dart';
import 'birth_plan_screen.dart';

/// What one official source for her state says Anganwadi centres give
/// pregnant women (Andhra Pradesh and Telangana so far), her own record of
/// what she received, and her Anganwadi worker's number. It never decides
/// what she is entitled to: it always says to ask the worker.
class AnganwadiScreen extends StatefulWidget {
  const AnganwadiScreen({super.key});

  @override
  State<AnganwadiScreen> createState() => _AnganwadiScreenState();
}

class _AnganwadiScreenState extends State<AnganwadiScreen> {
  late AppLocalizations t;
  bool _loading = true;
  bool _problem = false;
  Set<int> _months = {};
  AnganwadiState? _state;
  List<SavedContact> _workers = [];
  bool _contactsProblem = false;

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
    final r = await RationStore.load();
    final state = await RationStore.loadState();
    final plan = await BirthPlanStore.load();
    if (!mounted) return;
    setState(() {
      _months = r.months;
      _problem = r.hadProblem;
      _state = state;
      _workers = plan.contacts
          .where((c) => c.role == ContactRole.anganwadi)
          .toList();
      _contactsProblem = plan.hadProblem;
      _loading = false;
    });
  }

  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _chooseState(AnganwadiState s) async {
    try {
      await RationStore.saveState(s);
      if (mounted) setState(() => _state = s);
    } catch (_) {
      _toast(t.rationSaveFailed);
    }
  }

  Future<void> _tick(int month, bool on) async {
    final next = {..._months};
    on ? next.add(month) : next.remove(month);
    try {
      await RationStore.save(next);
      if (mounted) setState(() => _months = next);
    } catch (_) {
      _toast(t.rationSaveFailed);
    }
  }

  Future<void> _clearTicks() async {
    try {
      await RationStore.save({});
      if (mounted) {
        setState(() {
          _months = {};
          _problem = false;
        });
      }
    } catch (_) {
      _toast(t.rationSaveFailed);
    }
  }

  Future<void> _addWorker() async {
    final result = await showDialog<SavedContact>(
      context: context,
      builder: (_) => const ContactDialog(initialRole: ContactRole.anganwadi),
    );
    if (result == null) return;
    try {
      final plan = await BirthPlanStore.load();
      if (plan.hadProblem) {
        _toast(t.planUnreadable);
        return;
      }
      await BirthPlanStore.saveContacts([...plan.contacts, result]);
      if (mounted) _load();
    } catch (_) {
      _toast(t.planSaveFailed);
    }
  }

  Future<void> _call(SavedContact c) async {
    if (!await PhoneActions.dial(c.dialNumber)) _toast(t.planCallFailed);
  }

  Future<void> _openSearch() async {
    if (!await PhoneActions.openUrl(AnganwadiContent.centreSearchUrl)) {
      _toast(t.rationLinkFailed);
    }
  }

  List<SpokenPart> _spoken(AppLocalizations t, String lang) {
    final s = _state;
    return [
      SpokenPart(t.rationTitle, lang),
      SpokenPart(t.rationNotice, lang),
      if (s == null) SpokenPart(t.rationChooseState, lang),
      if (s != null) ...[
        SpokenPart(t.rationChartHeading, lang),
        if (s == AnganwadiState.andhraPradesh) ...[
          SpokenPart(t.rationApMonthly, lang),
          SpokenPart(t.rationApMilk, lang),
          SpokenPart(t.rationApKitNon, lang),
          SpokenPart(t.rationApKitTribal, lang),
          SpokenPart(t.rationApWhen, lang),
        ] else ...[
          SpokenPart(t.rationTsHot, lang),
          SpokenPart(t.rationTsEgg, lang),
          SpokenPart(t.rationTsMilk, lang),
          SpokenPart(t.rationTsAtCentre, lang),
        ],
        SpokenPart(t.rationSameEveryMonth, lang),
        SpokenPart(t.rationAskWorker, lang),
      ],
    ];
  }

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 6),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    ),
  );

  Widget _line(IconData icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
      ],
    ),
  );

  Widget _askWorker() => NoticeBox(
    kind: NoticeKind.calm,
    child: Text(
      t.rationAskWorker,
      style: const TextStyle(fontWeight: FontWeight.w600),
    ),
  );

  /// Andhra Pradesh: the department's current Saksham Anganwadi and Poshan
  /// 2.0 page (monthly take-home ration), then, folded away, the older 2019
  /// order with its mandal list.
  List<Widget> _andhraPradesh() => [
    _heading(t.rationChartHeading),
    _line(Icons.shopping_basket_outlined, t.rationApMonthly),
    _line(Icons.local_drink_outlined, t.rationApMilk),
    _line(Icons.shopping_basket_outlined, t.rationApKitNon),
    _line(Icons.shopping_basket_outlined, t.rationApKitTribal),
    const SizedBox(height: 8),
    Text(t.rationApWhen),
    const SizedBox(height: 8),
    Text(t.rationSameEveryMonth),
    const SizedBox(height: 8),
    _askWorker(),
    _heading(t.rationSourceHeading),
    Text(t.rationApSourceBody),
    const SizedBox(height: 4),
    Text(
      AnganwadiContent.andhraSourceTitle,
      style: const TextStyle(fontSize: 13),
    ),
    const SizedBox(height: 16),
    Card(
      child: ExpansionTile(
        title: Text(t.rationOlderHeading),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.rationOlderNote),
          _line(Icons.restaurant, t.rationHot),
          _line(Icons.egg_outlined, t.rationEgg),
          _line(Icons.local_drink_outlined, t.rationMilk),
          _line(Icons.shopping_basket_outlined, t.rationWeek1),
          _line(Icons.shopping_basket_outlined, t.rationWeek2),
          _line(Icons.shopping_basket_outlined, t.rationWeek3),
          _line(Icons.shopping_basket_outlined, t.rationWeek4),
          const SizedBox(height: 8),
          Text(t.rationSourceBody),
          const SizedBox(height: 4),
          Text(
            AnganwadiContent.sourceTitle,
            style: const TextStyle(fontSize: 13),
          ),
          _heading(t.rationMandalHeading),
          Text(t.rationMandalHint),
          const SizedBox(height: 8),
          for (final e in AnganwadiContent.mandalsByDistrict.entries)
            Card(
              child: ExpansionTile(
                title: Text(e.key),
                subtitle: Text(t.rationMandalCount(e.value.length)),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(e.value.join(', '))],
              ),
            ),
          const SizedBox(height: 4),
          Text(t.rationMandalNote),
        ],
      ),
    ),
  ];

  /// Telangana: the ArogyaLaxmi page's food list and what it says about
  /// where and by whom the meal is given.
  List<Widget> _telangana() => [
    _heading(t.rationChartHeading),
    _line(Icons.restaurant, t.rationTsHot),
    _line(Icons.egg_outlined, t.rationTsEgg),
    _line(Icons.local_drink_outlined, t.rationTsMilk),
    const SizedBox(height: 8),
    Text(t.rationTsAtCentre),
    const SizedBox(height: 8),
    Text(t.rationSameEveryMonth),
    const SizedBox(height: 8),
    _askWorker(),
    _heading(t.rationSourceHeading),
    Text(t.rationTsSourceBody),
    const SizedBox(height: 4),
    Text(
      AnganwadiContent.telanganaSourceTitle,
      style: const TextStyle(fontSize: 13),
    ),
    const SizedBox(height: 12),
    Text(t.rationTsCoverage),
    const SizedBox(height: 8),
    Text(t.rationTsEnrol),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t.rationTitle),
        actions: [ListenButton(parts: _spoken)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const MedicalReviewNotice(),
                NoticeBox(kind: NoticeKind.draft, child: Text(t.rationNotice)),
                const SizedBox(height: 8),
                Text(t.rationOnlyAp),
                _heading(t.rationStateHeading),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(t.rationStateAp),
                      selected: _state == AnganwadiState.andhraPradesh,
                      onSelected: (_) =>
                          _chooseState(AnganwadiState.andhraPradesh),
                    ),
                    ChoiceChip(
                      label: Text(t.rationStateTs),
                      selected: _state == AnganwadiState.telangana,
                      onSelected: (_) => _chooseState(AnganwadiState.telangana),
                    ),
                  ],
                ),
                if (_state == null) ...[
                  const SizedBox(height: 8),
                  Text(t.rationChooseState),
                ],
                if (_state == AnganwadiState.andhraPradesh) ..._andhraPradesh(),
                if (_state == AnganwadiState.telangana) ..._telangana(),
                _heading(t.rationContactHeading),
                if (_workers.isEmpty) Text(t.rationContactNone),
                for (final c in _workers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FilledButton.icon(
                      onPressed: () => _call(c),
                      icon: const Icon(Icons.call),
                      label: Text('${t.planCall(c.name)} · ${c.phone}'),
                    ),
                  ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: _contactsProblem ? null : _addWorker,
                    icon: const Icon(Icons.person_add_alt),
                    label: Text(t.rationContactAdd),
                  ),
                ),
                _heading(t.rationFindHeading),
                if (_state == AnganwadiState.telangana) ...[
                  Text(t.rationTsFindBody),
                  const SizedBox(height: 12),
                  const TelanganaCentreFinder(),
                ] else if (_state == null)
                  Text(t.rationFindBody)
                else ...[
                  Text(t.rationFindBody),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: _openSearch,
                      icon: const Icon(Icons.open_in_new),
                      label: Text(t.rationFindLink),
                    ),
                  ),
                ],
                _heading(t.rationMyHeading),
                if (_problem)
                  Text(
                    t.rationUnreadable,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                Text(t.rationMyHint),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var m = 1; m <= AnganwadiContent.months; m++)
                      FilterChip(
                        label: Text(t.rationMonth(m)),
                        selected: _months.contains(m),
                        onSelected: _problem ? null : (v) => _tick(m, v),
                      ),
                  ],
                ),
                if (_months.isNotEmpty || _problem)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: _clearTicks,
                      child: Text(t.rationClearTicks),
                    ),
                  ),
              ],
            ),
    );
  }
}

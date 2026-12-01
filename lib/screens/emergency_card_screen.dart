import 'package:flutter/material.dart';

import '../data/birth_plan.dart';
import '../data/warning_content.dart';
import '../l10n/app_localizations.dart';
import '../logic/emergency_card_text.dart';
import '../logic/phone_actions.dart';
import '../logic/read_aloud.dart';
import '../theme/app_theme.dart';
import '../widgets/listen_button.dart';
import '../widgets/medical_review_notice.dart';
import '../widgets/notice_box.dart';
import 'birth_plan_screen.dart';

/// One large-text page with the user's own hospital, transport and phone
/// numbers (from her birth plan). The app only shows what she typed.
class EmergencyCardScreen extends StatefulWidget {
  const EmergencyCardScreen({super.key});

  @override
  State<EmergencyCardScreen> createState() => _EmergencyCardScreenState();
}

class _EmergencyCardScreenState extends State<EmergencyCardScreen> {
  late AppLocalizations t;
  bool _loaded = false;
  bool _problem = false;
  BirthPlan _plan = const BirthPlan();
  List<SavedContact> _contacts = [];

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
    final r = await BirthPlanStore.load();
    if (!mounted) return;
    setState(() {
      _plan = r.plan;
      _contacts = r.contacts;
      _problem = r.hadProblem;
      _loaded = true;
    });
  }

  Future<void> _edit() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const BirthPlanScreen()));
    if (mounted) _load();
  }

  Future<void> _call(SavedContact c) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await PhoneActions.dial(c.dialNumber);
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(t.planCallFailed)));
  }

  Future<void> _share() async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await PhoneActions.share(
      EmergencyCardText.shareText(t, _plan, _contacts),
    );
    if (!ok) {
      messenger.showSnackBar(
        SnackBar(content: Text(t.emergencyCardShareFailed)),
      );
    }
  }

  List<SpokenPart> _spoken(AppLocalizations t, String lang) => [
    SpokenPart(t.emergencyCardTitle, lang),
    SpokenPart(t.warnEmergencyNumber(WarningContent.emergencyNumber), lang),
    for (final (label, value) in EmergencyCardText.details(t, _plan))
      SpokenPart('$label. $value', lang),
    for (final line in EmergencyCardText.contactLines(t, _contacts))
      SpokenPart(line, lang),
  ];

  @override
  Widget build(BuildContext context) {
    final empty = _plan.isEmpty && _contacts.isEmpty;
    final details = EmergencyCardText.details(t, _plan);
    return Scaffold(
      appBar: AppBar(
        title: Text(t.emergencyCardTitle),
        actions: [if (_loaded) ListenButton(parts: _spoken)],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const MedicalReviewNotice(),
                NoticeBox(
                  kind: NoticeKind.info,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Text(t.emergencyCardNotice),
                ),
                if (_problem)
                  NoticeBox(
                    kind: NoticeKind.draft,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Text(t.planUnreadable),
                  ),
                Card(
                  color: AppColors.dangerBg,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      t.warnEmergencyNumber(WarningContent.emergencyNumber),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (empty)
                  EmptyState(
                    icon: Icons.local_hospital_outlined,
                    text: t.emergencyCardEmpty,
                  ),
                for (final (label, value) in details)
                  Card(
                    child: ListTile(
                      title: Text(label, style: const TextStyle(fontSize: 14)),
                      subtitle: Text(
                        value,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                if (_contacts.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Semantics(
                    header: true,
                    child: Text(
                      t.emergencyCardNumbers,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final c in _contacts)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FilledButton.icon(
                        onPressed: () => _call(c),
                        icon: const Icon(Icons.call),
                        label: Text(
                          '${c.name} (${BirthPlanScreen.roleName(t, c.role)}) · ${c.phone}',
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _edit,
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(empty ? t.emergencyCardAdd : t.emergencyCardEdit),
                ),
                if (!empty && !_problem) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _share,
                    icon: const Icon(Icons.share_outlined),
                    label: Text(t.emergencyCardShare),
                  ),
                ],
              ],
            ),
    );
  }
}

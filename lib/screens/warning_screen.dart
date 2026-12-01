import 'package:flutter/material.dart';

import '../widgets/report_problem_button.dart';

import '../widgets/medical_review_notice.dart';

import '../data/content_translations.dart';
import '../data/birth_plan.dart';
import '../data/warning_content.dart';
import '../l10n/app_localizations.dart';
import '../logic/phone_actions.dart';
import '../theme/app_theme.dart';
import '../logic/read_aloud.dart';
import '../widgets/listen_button.dart';
import '../widgets/notice_box.dart';
import 'birth_plan_screen.dart';

class WarningScreen extends StatefulWidget {
  const WarningScreen({super.key});

  @override
  State<WarningScreen> createState() => _WarningScreenState();
}

class _WarningScreenState extends State<WarningScreen> {
  /// Hospital, ASHA, ANM and doctor numbers the user saved.
  List<SavedContact> _care = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await BirthPlanStore.load();
      if (!mounted) return;
      setState(() => _care = r.contacts.where((c) => c.isCare).toList());
    } catch (_) {}
  }

  Future<void> _call(SavedContact c) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await PhoneActions.dial(c.dialNumber);
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(t.planCallFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final isDraft =
        WarningContent.status != WarningReviewStatus.clinicallyReviewed;

    final List<Widget> children = [const MedicalReviewNotice()];

    if (isDraft) {
      children.add(
        NoticeBox(
          kind: NoticeKind.draft,
          margin: const EdgeInsets.only(bottom: 12),
          child: Text(
            t.commonDraftNotReviewed,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    children.add(
      Card(
        color: AppColors.dangerBg,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.warnGetHelp,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                contentText(context, WarningContent.emergencyMessage),
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                t.warnEmergencyNumber(WarningContent.emergencyNumber),
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );

    children.add(const SizedBox(height: 16));

    // One-tap calls to the user's own saved care numbers.
    children.add(
      Text(
        t.warnQuickCall,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
    children.add(const SizedBox(height: 8));
    if (_care.isEmpty) {
      children.add(Text(t.warnQuickCallNone));
    } else {
      for (final c in _care) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FilledButton.icon(
              onPressed: () => _call(c),
              icon: const Icon(Icons.call),
              label: Text(
                '${t.planCall(c.name)} (${BirthPlanScreen.roleName(t, c.role)})',
              ),
            ),
          ),
        );
      }
    }
    children.add(
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: () async {
            await Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const BirthPlanScreen()));
            _load();
          },
          child: Text(t.warnOpenPlan),
        ),
      ),
    );
    children.add(const SizedBox(height: 16));

    if (WarningContent.reviewedSymptoms.isEmpty) {
      children.add(
        Text(
          contentText(context, WarningContent.emptyListMessage),
          style: TextStyle(fontSize: 16),
        ),
      );
    } else {
      for (final s in WarningContent.reviewedSymptoms) {
        children.add(
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.warning_amber),
            title: Text(s),
          ),
        );
      }
    }

    children.add(const SizedBox(height: 16));
    children.add(
      Text(
        t.warnCannotDetect,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(t.homeTileWarnings),
        actions: [
          ListenButton(
            parts: (t, lang) => [
              SpokenPart(t.homeTileWarnings, lang),
              if (isDraft) SpokenPart(t.commonDraftNotReviewed, lang),
              SpokenPart(t.warnGetHelp, lang),
              ListenButton.content(WarningContent.emergencyMessage, lang),
              SpokenPart(
                t.warnEmergencyNumber(WarningContent.emergencyNumber),
                lang,
              ),
              if (WarningContent.reviewedSymptoms.isEmpty)
                ListenButton.content(WarningContent.emptyListMessage, lang),
              for (final s in WarningContent.reviewedSymptoms)
                SpokenPart(s, 'en'),
              SpokenPart(t.warnCannotDetect, lang),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...children,
          ReportProblemButton(page: t.homeTileWarnings),
        ],
      ),
    );
  }
}

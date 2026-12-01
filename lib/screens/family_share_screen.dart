import 'package:flutter/material.dart';

import '../widgets/medical_review_notice.dart';

import '../data/birth_plan.dart';
import '../data/warning_content.dart';
import '../l10n/app_localizations.dart';
import '../logic/date_text.dart';
import '../logic/family_summary.dart';
import '../logic/home_summary.dart';
import '../logic/phone_actions.dart';
import 'birth_plan_screen.dart';

/// Lets the user check and send a short summary to her family.
class FamilyShareScreen extends StatefulWidget {
  const FamilyShareScreen({super.key});

  @override
  State<FamilyShareScreen> createState() => _FamilyShareScreenState();
}

class _FamilyShareScreenState extends State<FamilyShareScreen> {
  late AppLocalizations t;
  HomeSummary? _summary;
  BirthPlanLoadResult? _plan;
  bool _pregnancy = true;
  bool _appointment = true;
  bool _planOn = true;
  bool _contacts = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    t = AppLocalizations.of(context);
  }

  @override
  void initState() {
    super.initState();
    Future.wait([HomeSummary.load(), BirthPlanStore.load()]).then((r) {
      if (!mounted) return;
      setState(() {
        _summary = r[0] as HomeSummary;
        _plan = r[1] as BirthPlanLoadResult;
      });
    });
  }

  String _message(BuildContext context) => FamilySummary.build(
    t: t,
    options: FamilySummaryOptions(
      pregnancy: _pregnancy,
      appointment: _appointment,
      plan: _planOn,
      contacts: _contacts,
    ),
    formatDate: (d) => DateText.date(context, d),
    formatDateTime: (d) => DateText.dateTime(context, d),
    roleName: (r) => BirthPlanScreen.roleName(t, r),
    emergencyNumber: WarningContent.emergencyNumber,
    progress: _summary?.progress,
    nextAppointment: _summary?.nextAppointment,
    plan: _plan?.plan ?? const BirthPlan(),
    contacts: _plan?.contacts ?? const [],
  );

  Future<void> _share(String text) async {
    final ok = await PhoneActions.share(text);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.familyShareFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_summary == null || _plan == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.familyTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final text = _message(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.familyTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const MedicalReviewNotice(),
          Text(t.familyIntro, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.familyIncludeDates),
            value: _pregnancy,
            onChanged: (v) => setState(() => _pregnancy = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.familyIncludeAppointment),
            value: _appointment,
            onChanged: (v) => setState(() => _appointment = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.familyIncludePlan),
            value: _planOn,
            onChanged: (v) => setState(() => _planOn = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.familyIncludeContacts),
            value: _contacts,
            onChanged: (v) => setState(() => _contacts = v),
          ),
          const SizedBox(height: 12),
          Semantics(
            header: true,
            child: Text(
              t.familyPreview,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 6),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(text, style: const TextStyle(fontSize: 15)),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _share(text),
            icon: const Icon(Icons.share),
            label: Text(t.familyShareButton),
          ),
        ],
      ),
    );
  }
}

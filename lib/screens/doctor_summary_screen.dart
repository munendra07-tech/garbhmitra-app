import 'package:flutter/material.dart';

import '../widgets/medical_review_notice.dart';

import '../data/appointment_store.dart';
import '../data/doctor_question.dart';
import '../data/medication_store.dart';
import '../data/pregnancy_date_store.dart';
import '../data/reading.dart';
import '../data/reminder_store.dart';
import '../l10n/app_localizations.dart';
import '../logic/date_text.dart';
import '../logic/doctor_summary.dart';
import '../logic/home_summary.dart';
import '../logic/phone_actions.dart';
import '../theme/app_theme.dart';
import '../widgets/notice_box.dart';

/// Gathers what she typed into GarbhMitra on one page, to show her doctor,
/// nurse or ASHA worker, or to share. She chooses what to include.
class DoctorSummaryScreen extends StatefulWidget {
  const DoctorSummaryScreen({super.key});

  @override
  State<DoctorSummaryScreen> createState() => _DoctorSummaryScreenState();
}

class _Data {
  PregnancyDateLoadResult? date;
  HomeSummary? home;
  AppointmentLoadResult? appointments;
  MedicationLoadResult? medicines;
  ReminderLoadResult? reminders;
  DoctorQuestionLoadResult? questions;
  ReadingLoadResult? readings;
}

class _DoctorSummaryScreenState extends State<DoctorSummaryScreen> {
  late AppLocalizations t;
  _Data? _data;
  bool _dates = true;
  bool _appointments = true;
  bool _medicines = true;
  bool _questions = true;
  bool _readings = true;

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
    final d = _Data();
    try {
      d.date = await PregnancyDateStore.load();
      d.home = await HomeSummary.load();
      d.appointments = await AppointmentStore.load();
      d.medicines = await MedicationStore.load();
      d.reminders = await ReminderStore.load();
      d.questions = await DoctorQuestionStore.load();
      d.readings = await ReadingStore.load();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _data = d);
  }

  String _text(BuildContext context) {
    final d = _data!;
    return DoctorSummary.build(
      t: t,
      options: DoctorSummaryOptions(
        dates: _dates,
        appointments: _appointments,
        medicines: _medicines,
        questions: _questions,
        readings: _readings,
      ),
      now: DateTime.now(),
      formatDate: (x) => DateText.date(context, x),
      formatDateTime: (x) => DateText.dateTime(context, x),
      formatTime: (h, m) => DateText.time(context, h, m),
      date: d.date?.record,
      progress: d.home?.progress,
      appointments: d.appointments?.entries ?? const [],
      medicines: d.medicines?.entries ?? const [],
      reminders: d.reminders?.entries ?? const [],
      questions: d.questions?.entries ?? const [],
      readings: d.readings?.entries ?? const [],
    );
  }

  Future<void> _share(String text) async {
    final ok = await PhoneActions.share(text);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.familyShareFailed)));
    }
  }

  void _fullScreen(String text) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(t.doctorTitle)),
          backgroundColor: AppColors.white,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: SelectableText(
                text,
                style: const TextStyle(fontSize: 20, height: 1.4),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_data == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.doctorTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final text = _text(context);
    Widget option(String label, bool value, ValueChanged<bool> onChanged) =>
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          value: value,
          onChanged: onChanged,
        );
    return Scaffold(
      appBar: AppBar(title: Text(t.doctorTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const MedicalReviewNotice(),
          Text(t.doctorIntro, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 8),
          NoticeBox(kind: NoticeKind.info, child: Text(t.doctorPrivacy)),
          const SizedBox(height: 8),
          option(
            t.doctorIncludeDates,
            _dates,
            (v) => setState(() {
              _dates = v;
            }),
          ),
          option(
            t.doctorIncludeAppointments,
            _appointments,
            (v) => setState(() {
              _appointments = v;
            }),
          ),
          option(
            t.doctorIncludeMedicines,
            _medicines,
            (v) => setState(() {
              _medicines = v;
            }),
          ),
          option(
            t.doctorIncludeQuestions,
            _questions,
            (v) => setState(() {
              _questions = v;
            }),
          ),
          option(
            t.doctorIncludeReadings,
            _readings,
            (v) => setState(() {
              _readings = v;
            }),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => _fullScreen(text),
                icon: const Icon(Icons.fullscreen),
                label: Text(t.doctorShowFull),
              ),
              OutlinedButton.icon(
                onPressed: () => _share(text),
                icon: const Icon(Icons.share),
                label: Text(t.doctorShare),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SelectableText(text, style: const TextStyle(fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'food_screen.dart';
import '../data/app_language.dart';
import '../data/pregnancy_date_store.dart';
import '../l10n/app_localizations.dart';
import '../logic/app_lock.dart';
import '../logic/backup.dart';
import '../logic/backup_lock.dart';
import '../logic/date_text.dart';
import '../logic/my_data.dart';
import '../logic/showcase.dart';
import 'language_screen.dart';
import 'password_dialog.dart';

/// Saves and opens backup files. Replaced in tests.
class BackupFiles {
  const BackupFiles();

  /// Lets the user choose where to save. Returns false if they cancelled.
  Future<bool> save(String fileName, Uint8List bytes) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/json',
    );
    return uri != null;
  }

  /// Lets the user choose a file. Returns its text, or null if cancelled.
  Future<String?> pick() async {
    final files = await FilePicker.pickFiles();
    if (files.isEmpty) return null;
    final bytes = await files.first.readAsBytes();
    return utf8.decode(bytes, allowMalformed: true);
  }
}

/// Shows what GarbhMitra has saved on this phone, lets the user keep a copy
/// (backup and restore) and delete all of it.
class MyDataScreen extends StatefulWidget {
  final BackupFiles files;

  /// Shows "Fill with sample data" (showcase build only; tests set it).
  final bool showSampleData;

  /// Locks and unlocks password-protected copies. Replaced in tests.
  final BackupLock lock;
  const MyDataScreen({
    super.key,
    this.files = const BackupFiles(),
    this.lock = const BackupLock(),
    this.showSampleData = kShowcase,
  });

  @override
  State<MyDataScreen> createState() => _MyDataScreenState();
}

class _MyDataScreenState extends State<MyDataScreen> {
  MyDataSummary? _summary;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await MyData.load();
    if (!mounted) return;
    setState(() => _summary = s);
  }

  static String _sectionName(AppLocalizations t, MyDataSection s) {
    switch (s) {
      case MyDataSection.pregnancyDate:
        return t.myDataPregnancyDate;
      case MyDataSection.medicines:
        return t.myDataMedicines;
      case MyDataSection.medicineReminders:
        return t.myDataMedicineReminders;
      case MyDataSection.appointments:
        return t.homeTileAppointments;
      case MyDataSection.personalReminders:
        return t.myDataPersonalReminders;
      case MyDataSection.questions:
        return t.homeTileQuestions;
      case MyDataSection.birthPlan:
        return t.myDataPlan;
      case MyDataSection.hospitalBag:
        return t.myDataBag;
      case MyDataSection.workMode:
        return t.workTitle;
      case MyDataSection.anganwadiRation:
        return t.rationTitle;
      case MyDataSection.readings:
        return t.myDataReadings;
      case MyDataSection.contractions:
        return t.myDataContractions;
    }
  }

  Future<void> _fillSample() async {
    final t = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.showcaseFillTitle),
        content: Text(t.showcaseFillBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.showcaseFill),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await MyData.deleteAll(keepLanguage: true);
      await SampleData.fill();
      await _load();
      _toast(t.showcaseFilled);
    } catch (_) {
      _toast(t.myDataDeleteFailed);
    }
  }

  Future<void> _deleteAll() async {
    final t = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.myDataConfirmTitle),
        content: Text(t.myDataConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: Text(t.myDataConfirmAction),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await MyData.deleteAll();
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.myDataDeleted)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.myDataDeleteFailed)));
    }
  }

  void _toast(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// Runs [work] while a small "please wait" box is shown.
  Future<T> _whileBusy<T>(String label, Future<T> Function() work) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 20),
              Expanded(child: Text(label)),
            ],
          ),
        ),
      ),
    );
    try {
      return await work();
    } finally {
      navigator.pop();
    }
  }

  Future<void> _saveCopy() async {
    final t = AppLocalizations.of(context);
    // Ask first: with or without a password.
    final usePassword = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.backupChooseTitle),
        content: Text(t.backupChooseBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.backupWithoutPassword),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.backupWithPassword),
          ),
        ],
      ),
    );
    if (usePassword == null || !mounted) return;
    String? password;
    if (usePassword) {
      password = await showPasswordDialog(context, create: true);
      if (password == null || !mounted) return;
    }
    try {
      final now = DateTime.now();
      var text = await Backup.create(now: now);
      if (password != null) {
        final pw = password;
        final plain = text;
        text = await _whileBusy(
          t.backupLocking,
          () => widget.lock.protect(plain, pw),
        );
      }
      final saved = await widget.files.save(
        Backup.fileName(now),
        Uint8List.fromList(utf8.encode(text)),
      );
      if (saved) {
        _toast(password != null ? t.backupSavedProtected : t.backupSaved);
      }
    } catch (_) {
      _toast(t.backupSaveFailed);
    }
  }

  Future<void> _restore() async {
    final t = AppLocalizations.of(context);
    String? text;
    try {
      text = await widget.files.pick();
    } catch (_) {
      _toast(t.backupRestoreFailed);
      return;
    }
    if (text == null || !mounted) return;
    // A password-protected copy: ask for the password until it opens the
    // copy or the user cancels.
    if (BackupLock.isProtected(text)) {
      final locked = text;
      String? error;
      while (true) {
        final password = await showPasswordDialog(
          context,
          create: false,
          error: error,
        );
        if (password == null || !mounted) return;
        try {
          text = await _whileBusy(
            t.backupUnlocking,
            () => widget.lock.unprotect(locked, password),
          );
          break;
        } on WrongPasswordException {
          // Ask again, with the message inside the password box.
          error = t.backupWrongPassword;
        } on FormatException {
          _toast(t.backupDamaged);
          return;
        } catch (_) {
          _toast(t.backupRestoreFailed);
          return;
        }
        if (!mounted) return;
      }
      if (!mounted) return;
    }
    final result = Backup.read(text!);
    switch (result.problem) {
      case BackupProblem.notBackup:
        _toast(t.backupNotBackup);
        return;
      case BackupProblem.newerVersion:
        _toast(t.backupNewerVersion);
        return;
      case BackupProblem.damaged:
        _toast(t.backupDamaged);
        return;
      case null:
        break;
    }
    final created = result.createdAt;
    final when = created == null
        ? t.backupUnknownDate
        : DateText.date(context, created.toLocal());
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.backupConfirmTitle),
        content: Text(t.backupConfirmBody(when)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.backupConfirmAction),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await Backup.restore(result.values);
      await AppLanguages.load();
      await AppLock.load();
      await _load();
      _toast(t.backupRestored);
    } catch (_) {
      _toast(t.backupRestoreFailed);
    }
  }

  /// Switching the app lock on or off needs the phone's own check first,
  /// so someone else using the phone cannot switch it off.
  Future<void> _setLock(bool on) async {
    final t = AppLocalizations.of(context);
    final r = await AppLock.auth.check(on ? t.lockReasonOn : t.lockReasonOff);
    if (!mounted) return;
    switch (r) {
      case UnlockResult.ok:
        await AppLock.setEnabled(on);
        _toast(on ? t.lockOn : t.lockOff);
      case UnlockResult.noScreenLock:
        _toast(t.lockNeedsScreenLock);
      case UnlockResult.failed:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = _summary;
    if (s == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.myDataTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final date = s.pregnancyDate;
    final dateText = date == null
        ? t.myDataNoneSaved
        : (date.kind == DateKind.lmp
              ? t.myDataLmpOn(DateText.date(context, date.date))
              : t.myDataDueOn(DateText.date(context, date.date)));
    final diet = FoodScreen.dietName(t, s.diet);

    return Scaffold(
      appBar: AppBar(title: Text(t.myDataTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(t.myDataIntro, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.timeline),
                  title: Text(t.myDataPregnancyDate),
                  subtitle: Text(dateText),
                ),
                ListTile(
                  leading: const Icon(Icons.restaurant),
                  title: Text(t.foodTitle),
                  subtitle: Text('$diet · ${t.myDataFoodTicks(s.foodTicks)}'),
                ),
                ListTile(
                  leading: const Icon(Icons.medication),
                  title: Text(t.homeTileMedication),
                  subtitle: Text(
                    '${t.myDataMedicineCount(s.medicines)} · '
                    '${t.myDataReminderCount(s.medicineReminders)}',
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.event),
                  title: Text(t.homeTileAppointments),
                  subtitle: Text(t.myDataAppointmentCount(s.appointments)),
                ),
                ListTile(
                  leading: const Icon(Icons.alarm),
                  title: Text(t.myDataPersonalReminders),
                  subtitle: Text(t.myDataReminderCount(s.personalReminders)),
                ),
                ListTile(
                  leading: const Icon(Icons.rice_bowl_outlined),
                  title: Text(t.rationTitle),
                  subtitle: Text(t.myDataCountItems(s.rationMonths)),
                ),
                ListTile(
                  leading: const Icon(Icons.work_outline),
                  title: Text(t.workTitle),
                  subtitle: Text(t.myDataCountItems(s.workReminders)),
                ),
                ListTile(
                  leading: const Icon(Icons.question_answer_outlined),
                  title: Text(t.homeTileQuestions),
                  subtitle: Text(t.myDataQuestionCount(s.questions)),
                ),
                ListTile(
                  leading: const Icon(Icons.local_hospital_outlined),
                  title: Text(t.myDataPlan),
                  subtitle: Text(t.myDataContactCount(s.contacts)),
                ),
                ListTile(
                  leading: const Icon(Icons.luggage_outlined),
                  title: Text(t.myDataBag),
                  subtitle: Text(t.myDataBagCount(s.bagTicked)),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: Text(t.myDataMcp),
                  subtitle: Text(t.myDataPhotoCount(s.mcpPhotos)),
                ),
                ListTile(
                  leading: const Icon(Icons.monitor_heart_outlined),
                  title: Text(t.myDataReadings),
                  subtitle: Text(t.myDataCountItems(s.readings)),
                ),
                ListTile(
                  leading: const Icon(Icons.timer_outlined),
                  title: Text(t.myDataContractions),
                  subtitle: Text(t.myDataCountItems(s.contractions)),
                ),
              ],
            ),
          ),
          if (s.unreadable.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              t.myDataUnreadable(
                s.unreadable.map((x) => _sectionName(t, x)).join(', '),
              ),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 8),
          Text(t.myDataChangeHint),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              t.backupHeading,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          Text(t.backupIntro),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: s.isEmpty ? null : _saveCopy,
            icon: const Icon(Icons.save_alt),
            label: Text(t.backupSaveButton),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _restore,
            icon: const Icon(Icons.restore),
            label: Text(t.backupRestoreButton),
          ),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              t.languageTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          ValueListenableBuilder<Locale?>(
            valueListenable: AppLanguages.current,
            builder: (context, chosen, _) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.translate),
              title: Text(
                chosen == null
                    ? t.languagePhone
                    : AppLanguages.all
                          .firstWhere(
                            (l) => l.code == chosen.languageCode,
                            orElse: () => AppLanguages.all.first,
                          )
                          .nativeName,
              ),
              subtitle: Text(t.languageChangeHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const LanguageScreen())),
            ),
          ),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              t.lockHeading,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: AppLock.enabled,
            builder: (context, on, _) => SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.lockSwitch),
              subtitle: Text(t.lockSwitchHelp),
              value: on,
              onChanged: _setLock,
            ),
          ),
          if (widget.showSampleData) ...[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _fillSample,
              icon: const Icon(Icons.auto_awesome),
              label: Text(t.showcaseFill),
            ),
          ],
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: s.isEmpty ? null : _deleteAll,
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            icon: const Icon(Icons.delete_forever),
            label: Text(t.myDataDeleteButton),
          ),
          if (s.isEmpty) ...[
            const SizedBox(height: 8),
            Text(t.myDataNothingSaved),
          ],
        ],
      ),
    );
  }
}

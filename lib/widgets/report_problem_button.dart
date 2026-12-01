import 'package:flutter/material.dart';

import '../data/app_info.dart';
import '../data/warning_content.dart';
import '../l10n/app_localizations.dart';
import '../logic/phone_actions.dart';
import 'notice_box.dart';

/// "Report a problem with this page": lets her tell the GarbhMitra team
/// that some information looks wrong, unclear or badly translated
/// (CLAUDE.md section 5: a way to correct unsafe content quickly).
///
/// The message holds only the page name, the app language and version, the
/// kind of problem and what she types. It never adds her saved data.
class ReportProblemButton extends StatelessWidget {
  /// The page's title, as shown to her.
  final String page;
  const ReportProblemButton({super.key, required this.page});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          icon: const Icon(Icons.flag_outlined),
          label: Text(t.reportButton),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => _ReportDialog(page: page),
          ),
        ),
      ),
    );
  }

  /// The text that is shared. Pure, so it can be tested.
  static String message({
    required AppLocalizations t,
    required String page,
    required String language,
    required String problem,
    required String details,
  }) {
    return [
      t.reportMessageHeader,
      if (AppInfo.feedbackEmail.isNotEmpty)
        t.reportMessageTo(AppInfo.feedbackEmail),
      t.reportMessagePage(page),
      t.reportMessageLanguage(language),
      t.reportMessageVersion(AppInfo.version),
      t.reportMessageProblem(problem),
      if (details.trim().isNotEmpty) t.reportMessageDetails(details.trim()),
    ].join('\n');
  }
}

enum _Kind { wrong, unclear, translation, other }

class _ReportDialog extends StatefulWidget {
  final String page;
  const _ReportDialog({required this.page});

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _details = TextEditingController();
  _Kind _kind = _Kind.wrong;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  String _name(AppLocalizations t, _Kind k) => switch (k) {
    _Kind.wrong => t.reportKindWrong,
    _Kind.unclear => t.reportKindUnclear,
    _Kind.translation => t.reportKindTranslation,
    _Kind.other => t.reportKindOther,
  };

  Future<void> _send() async {
    final t = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final text = ReportProblemButton.message(
      t: t,
      page: widget.page,
      language: Localizations.localeOf(context).languageCode,
      problem: _name(t, _kind),
      details: _details.text,
    );
    navigator.pop();
    final ok = await PhoneActions.share(text);
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(t.reportFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(t.reportTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NoticeBox(
              kind: NoticeKind.info,
              child: Text(t.reportEmergency(WarningContent.emergencyNumber)),
            ),
            const SizedBox(height: 8),
            RadioGroup<_Kind>(
              groupValue: _kind,
              onChanged: (v) => setState(() => _kind = v ?? _kind),
              child: Column(
                children: [
                  for (final k in _Kind.values)
                    RadioListTile<_Kind>(
                      contentPadding: EdgeInsets.zero,
                      value: k,
                      title: Text(_name(t, k)),
                    ),
                ],
              ),
            ),
            TextField(
              controller: _details,
              minLines: 2,
              maxLines: 5,
              maxLength: 500,
              decoration: InputDecoration(
                labelText: t.reportDetailsLabel,
                helperText: t.reportDetailsHint,
                helperMaxLines: 3,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.commonCancel),
        ),
        TextButton(onPressed: _send, child: Text(t.reportSend)),
      ],
    );
  }
}

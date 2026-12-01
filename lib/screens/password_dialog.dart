import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../logic/backup_lock.dart';
import '../theme/app_theme.dart';
import '../widgets/notice_box.dart';

/// Asks for a copy's password. With [create] true it asks twice and warns
/// that a forgotten password cannot be recovered. Returns the password, or
/// null on Cancel.
///
/// The dialog owns its text controllers and frees them only after it has
/// fully closed (see text_input_dialog.dart).
/// [error] is shown under the field when the dialog opens (for example
/// after a wrong password).
Future<String?> showPasswordDialog(
  BuildContext context, {
  required bool create,
  String? error,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _PasswordDialog(create: create, error: error),
  );
}

class _PasswordDialog extends StatefulWidget {
  final bool create;
  final String? error;
  const _PasswordDialog({required this.create, this.error});

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _first = TextEditingController();
  final _second = TextEditingController();
  bool _hidden = true;
  late String? _error = widget.error;

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    super.dispose();
  }

  void _submit() {
    final t = AppLocalizations.of(context);
    final p = _first.text;
    if (widget.create) {
      if (p.length < BackupLock.minPasswordLength) {
        setState(() => _error = t.backupPasswordTooShort);
        return;
      }
      if (p != _second.text) {
        setState(() => _error = t.backupPasswordMismatch);
        return;
      }
    } else if (p.isEmpty) {
      return;
    }
    Navigator.of(context).pop(p);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final toggle = IconButton(
      tooltip: _hidden ? t.backupPasswordShow : t.backupPasswordHide,
      icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
      onPressed: () => setState(() => _hidden = !_hidden),
    );
    return AlertDialog(
      title: Text(widget.create ? t.backupPasswordTitle : t.backupUnlockTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.create) ...[
              Text(t.backupUnlockBody),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _first,
              autofocus: true,
              obscureText: _hidden,
              enableSuggestions: false,
              autocorrect: false,
              textInputAction: widget.create
                  ? TextInputAction.next
                  : TextInputAction.done,
              decoration: InputDecoration(
                labelText: t.backupPasswordLabel,
                suffixIcon: toggle,
                errorText: widget.create ? null : _error,
                errorMaxLines: 3,
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: (_) => widget.create ? null : _submit(),
            ),
            if (widget.create) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _second,
                obscureText: _hidden,
                enableSuggestions: false,
                autocorrect: false,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: t.backupPasswordConfirmLabel,
                  errorText: _error,
                  errorMaxLines: 3,
                ),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 12),
              NoticeBox(
                kind: NoticeKind.info,
                child: Text(
                  t.backupPasswordWarning,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.commonCancel),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(
            widget.create ? t.backupPasswordContinue : t.backupUnlockAction,
          ),
        ),
      ],
    );
  }
}

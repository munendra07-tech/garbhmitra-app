import 'package:flutter/material.dart';

/// Shows a dialog with one text box. Returns the typed text when Save is
/// pressed, or null on Cancel.
///
/// The dialog owns its text controller and frees it only after the dialog
/// has fully closed (freeing it earlier crashes the closing animation).
Future<String?> showTextInputDialog(
  BuildContext context, {
  required String title,
  required String hint,
  required String cancelLabel,
  required String saveLabel,
  int maxLength = 300,
  int minLines = 1,
  int maxLines = 1,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _TextInputDialog(
      title: title,
      hint: hint,
      cancelLabel: cancelLabel,
      saveLabel: saveLabel,
      maxLength: maxLength,
      minLines: minLines,
      maxLines: maxLines,
    ),
  );
}

class _TextInputDialog extends StatefulWidget {
  final String title;
  final String hint;
  final String cancelLabel;
  final String saveLabel;
  final int maxLength;
  final int minLines;
  final int maxLines;

  const _TextInputDialog({
    required this.title,
    required this.hint,
    required this.cancelLabel,
    required this.saveLabel,
    required this.maxLength,
    required this.minLines,
    required this.maxLines,
  });

  @override
  State<_TextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<_TextInputDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: widget.minLines,
        maxLines: widget.maxLines,
        maxLength: widget.maxLength,
        decoration: InputDecoration(hintText: widget.hint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(widget.saveLabel),
        ),
      ],
    );
  }
}

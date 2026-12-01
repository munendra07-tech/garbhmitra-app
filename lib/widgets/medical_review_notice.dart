import 'package:flutter/material.dart';

import '../data/app_language.dart';
import '../l10n/app_localizations.dart';
import 'notice_box.dart';

/// On screens with health information: in a language whose health wording
/// is still waiting for review by a qualified health professional, says so
/// (owner decision, 11 Nov 2026). Shows nothing in English or in a
/// reviewed language. Everyday screen text is never marked.
class MedicalReviewNotice extends StatelessWidget {
  const MedicalReviewNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    if (!AppLanguages.medicalPending(code)) return const SizedBox.shrink();
    return NoticeBox(
      kind: NoticeKind.calm,
      margin: const EdgeInsets.only(bottom: 12),
      child: Text(AppLocalizations.of(context).medicalReviewPendingNotice),
    );
  }
}

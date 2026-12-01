import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../widgets/medical_review_notice.dart';

import '../data/warning_content.dart';
import '../l10n/app_localizations.dart';
import '../logic/auth_service.dart';
import '../logic/phone_actions.dart';
import 'auth_phone_screen.dart';
import 'my_data_screen.dart';
import '../theme/app_theme.dart';

/// Plain-language page: what the app is, what it saves, and how to delete
/// it (instructions section 10: understandable privacy disclosures).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Widget _section(String heading, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(body, style: const TextStyle(fontSize: 16)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.aboutTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const MedicalReviewNotice(),
          _section(t.aboutWhatHeading, t.aboutWhatBody),
          _section(t.aboutNotHeading, t.aboutNotBody),
          _section(t.aboutSavedHeading, t.aboutSavedBody),
          _section(t.aboutDeleteHeading, t.aboutDeleteBody),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.folder_shared),
              label: Text(t.aboutOpenMyData),
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const MyDataScreen())),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.share),
              label: Text(t.shareAppButton),
              onPressed: () => PhoneActions.share(t.shareAppText),
            ),
          ),
          // Temporary: the sign-in screens can be seen in development builds
          // only, until a real sign-in service is chosen and checked.
          if (kDebugMode) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.login),
                label: Text(t.authPreviewEntry),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        const AuthPhoneScreen(service: PreviewAuthService()),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Card(
            color: AppColors.dangerBg,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                t.aboutEmergency(WarningContent.emergencyNumber),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(t.aboutDraftStatus, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../data/app_language.dart';
import '../l10n/app_localizations.dart';
import '../logic/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/notice_box.dart';
import 'language_screen.dart';

/// Sign in to an existing account, or create a new one.
enum AuthMode { signIn, register }

/// The shared layout of the sign-in screens: language button, preview
/// notice, picture, title, subtitle, then the screen's own content.
/// Narrow on tablets, scrolls at large text sizes.
class AuthPage extends StatelessWidget {
  final AuthService service;
  final String image;
  final String imageLabel;
  final String title;
  final String? subtitle;
  final List<Widget> children;

  const AuthPage({
    super.key,
    required this.service,
    required this.image,
    required this.imageLabel,
    required this.title,
    this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(actions: const [_LanguageButton(), SizedBox(width: 8)]),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.ivory, AppColors.ivory, AppColors.peachSoft],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                children: [
                  if (service.isPreview)
                    NoticeBox(
                      kind: NoticeKind.draft,
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Text(t.authPreviewNotice),
                    ),
                  AuthIllustration(
                    image: image,
                    label: imageLabel,
                    // Smaller picture at large text, so the form stays near.
                    height: MediaQuery.textScalerOf(context).scale(10) > 15
                        ? 120
                        : 170,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      subtitle!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  ...children,
                  const SizedBox(height: 28),
                  const _LeafRow(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A picture in a soft rounded frame, with a spoken description.
class AuthIllustration extends StatelessWidget {
  final String image;
  final String label;
  final double height;

  const AuthIllustration({
    super.key,
    required this.image,
    required this.label,
    this.height = 170,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        image: true,
        label: label,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Image.asset(
            image,
            height: height,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => Container(
              height: height,
              width: height,
              color: AppColors.sageSoft,
              child: const Icon(Icons.spa, color: AppColors.sageDeep, size: 48),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the language choice; shows the current language in its own name.
class _LanguageButton extends StatelessWidget {
  const _LanguageButton();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final code = Localizations.localeOf(context).languageCode;
    final name = AppLanguages.all
        .firstWhere((l) => l.code == code, orElse: () => AppLanguages.all[0])
        .nativeName;
    return Tooltip(
      message: t.authChangeLanguage,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.border),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
        icon: const Icon(Icons.translate, size: 18),
        label: Text(name),
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const LanguageScreen())),
      ),
    );
  }
}

/// Small botanical detail at the foot of each screen (decoration only).
class _LeafRow extends StatelessWidget {
  const _LeafRow();

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.eco, color: AppColors.sage, size: 20),
        SizedBox(width: 6),
        Icon(Icons.spa, color: AppColors.peach, size: 22),
        SizedBox(width: 6),
        Icon(Icons.eco, color: AppColors.lavender, size: 20),
      ],
    ),
  );
}

/// A full-width main button that shows a spinner while busy.
class AuthMainButton extends StatelessWidget {
  final String label;
  final bool busy;
  final VoidCallback? onPressed;

  const AuthMainButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      onPressed: busy ? null : onPressed,
      child: busy
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : Text(label, textAlign: TextAlign.center),
    ),
  );
}

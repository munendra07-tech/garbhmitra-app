import 'package:flutter/material.dart';

import '../data/app_language.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

/// Shown once, on the very first start: which language does she want?
/// English is already selected (the default). Tapping a language switches
/// the app at once, so she sees it before going on. The title is shown in
/// all three languages, because she may not read English.
class LanguageWelcomeScreen extends StatefulWidget {
  const LanguageWelcomeScreen({super.key});

  @override
  State<LanguageWelcomeScreen> createState() => _LanguageWelcomeScreenState();
}

class _LanguageWelcomeScreenState extends State<LanguageWelcomeScreen> {
  bool _saving = false;

  Future<void> _continue() async {
    if (_saving) return;
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    final code = AppLanguages.current.value?.languageCode;
    try {
      // Saving marks the choice as made, so this screen is not shown again.
      await AppLanguages.choose(
        code ?? AppLanguages.defaultLocale.languageCode,
      );
    } catch (_) {}
    AppLanguages.needsChoice = false;
    navigator.pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ValueListenableBuilder<Locale?>(
              valueListenable: AppLanguages.current,
              builder: (context, chosen, _) {
                final selected =
                    chosen?.languageCode ??
                    AppLanguages.defaultLocale.languageCode;
                return ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const ExcludeSemantics(
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: AppColors.sageSoft,
                        child: Icon(
                          Icons.translate,
                          size: 36,
                          color: AppColors.sageDeep,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // "Choose your language" in each language, so everyone
                    // can read it.
                    for (final l in AppLanguages.all)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          lookupAppLocalizations(Locale(l.code))
                              .languageWelcomeTitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: l.code == selected ? 24 : 18,
                            fontWeight: l.code == selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: l.code == selected
                                ? AppColors.ink
                                : AppColors.inkSoft,
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    for (final l in AppLanguages.all)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _LanguageOption(
                          name: l.nativeName,
                          selected: l.code == selected,
                          onTap: () => AppLanguages.choose(l.code),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      t.languageWelcomeNote,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.inkSoft),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: _saving ? null : _continue,
                      child: Text(t.languageWelcomeContinue),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// One large language choice with a tick when selected.
class _LanguageOption extends StatelessWidget {
  final String name;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.sageSoft : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          side: BorderSide(
            color: selected ? AppColors.sageDeep : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                ExcludeSemantics(
                  child: Icon(
                    selected ? Icons.check_circle : Icons.circle_outlined,
                    color: selected ? AppColors.sageDeep : AppColors.outline,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

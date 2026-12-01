import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/app_language.dart';
import 'data/local_encryption.dart';
import 'l10n/app_localizations.dart';
import 'logic/app_lock.dart';
import 'screens/app_lock_screen.dart';
import 'screens/language_welcome_screen.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

export 'screens/home_screen.dart' show HomeScreen;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Encrypt saved data on the phone. Must run before anything reads it.
  await LocalEncryption.install();
  // The language the user chose inside the app (if any).
  await AppLanguages.load();
  // Optional app lock: locks at start-up if the user switched it on.
  await AppLock.install();
  runApp(const GarbhMitraApp());
}

class GarbhMitraApp extends StatelessWidget {
  const GarbhMitraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: AppLanguages.current,
      builder: (context, chosen, _) => _app(chosen),
    );
  }

  Widget _app(Locale? chosen) {
    return MaterialApp(
      // null follows the phone's language.
      locale: chosen,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // Screen text comes from lib/l10n/app_<language>.arb.
      // English, Telugu and Hindi files exist; lines not yet translated show
      // in English. The phone's language is used unless the user chose one.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // The optional app lock covers every screen while locked.
      builder: (context, child) => AppLockGate(child: child!),
      // First start: ask which language she wants (English is chosen
      // already), then the home screen.
      home: AppLanguages.needsChoice
          ? const LanguageWelcomeScreen()
          : const HomeScreen(),
    );
  }
}

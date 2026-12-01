import 'package:flutter/material.dart';

import '../data/app_language.dart';
import '../l10n/app_localizations.dart';
import '../widgets/notice_box.dart';

/// Lets the user choose the app's language.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.languageTitle)),
      body: ValueListenableBuilder<Locale?>(
        valueListenable: AppLanguages.current,
        builder: (context, current, _) {
          // 'phone' stands for "follow the phone's language".
          const phone = 'phone';
          final selected = current?.languageCode ?? phone;
          Widget option(String code, String label) => RadioListTile<String>(
            contentPadding: EdgeInsets.zero,
            value: code,
            title: Text(label, style: const TextStyle(fontSize: 18)),
          );
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              RadioGroup<String>(
                groupValue: selected,
                onChanged: (v) =>
                    AppLanguages.choose(v == null || v == phone ? null : v),
                child: Column(
                  children: [
                    option(phone, t.languagePhone),
                    for (final l in AppLanguages.all)
                      option(l.code, l.nativeName),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              NoticeBox(kind: NoticeKind.info, child: Text(t.languageNote)),
            ],
          );
        },
      ),
    );
  }
}

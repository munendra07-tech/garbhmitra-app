import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../logic/auth_service.dart';
import '../logic/date_text.dart';
import 'auth_page.dart';

/// First-time registration: asks only for a name to greet the user by and
/// the expected due date, both optional (instructions section H: minimal
/// data). In the preview nothing is saved.
class AuthProfileScreen extends StatefulWidget {
  final AuthService service;

  const AuthProfileScreen({super.key, required this.service});

  @override
  State<AuthProfileScreen> createState() => _AuthProfileScreenState();
}

class _AuthProfileScreenState extends State<AuthProfileScreen> {
  final _name = TextEditingController();
  DateTime? _dueDate;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    // Close the keyboard so it does not reopen after the calendar.
    FocusScope.of(context).unfocus();
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 300)),
    );
    if (picked != null && mounted) setState(() => _dueDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AuthPage(
      service: widget.service,
      image: 'assets/images/auth/auth_profile.webp',
      imageLabel: t.authImageProfile,
      title: t.authProfileTitle,
      subtitle: t.authProfileSubtitle,
      children: [
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.name],
          decoration: InputDecoration(
            labelText: t.authNameLabel,
            prefixIcon: const Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          t.authDueDateLabel,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: const Icon(Icons.calendar_month),
            title: Text(
              _dueDate == null
                  ? t.authDueDateNotChosen
                  : DateText.date(context, _dueDate!),
            ),
            onTap: _chooseDate,
          ),
        ),
        // Buttons sit below the date, so they fit at large text sizes.
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              icon: const Icon(Icons.edit_calendar),
              label: Text(t.authDueDateChoose),
              onPressed: _chooseDate,
            ),
            if (_dueDate != null)
              TextButton(
                onPressed: () => setState(() => _dueDate = null),
                child: Text(t.authDueDateClear),
              ),
          ],
        ),
        const SizedBox(height: 20),
        AuthMainButton(
          label: t.authContinue,
          onPressed: () =>
              AuthDoneScreen.open(Navigator.of(context), widget.service),
        ),
      ],
    );
  }
}

/// Last screen: welcome, then back to the home screen.
class AuthDoneScreen extends StatelessWidget {
  final AuthService service;

  const AuthDoneScreen({super.key, required this.service});

  /// Opens the welcome screen with only the home screen behind it, so Back
  /// does not return to the code screens.
  static void open(NavigatorState navigator, AuthService service) {
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => AuthDoneScreen(service: service)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AuthPage(
      service: service,
      image: 'assets/images/auth/auth_done.webp',
      imageLabel: t.authImageDone,
      title: t.authDoneTitle,
      subtitle: service.isPreview ? t.authDonePreview : t.authDoneBody,
      children: [
        AuthMainButton(
          label: t.authGoHome,
          onPressed: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ],
    );
  }
}

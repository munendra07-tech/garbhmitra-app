import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../logic/auth_service.dart';
import '../logic/indian_mobile.dart';
import '../theme/app_theme.dart';
import 'auth_code_screen.dart';
import 'auth_page.dart';

/// First sign-in screen: the user types their 10-digit mobile number.
/// One screen serves both "sign in" and "create an account".
class AuthPhoneScreen extends StatefulWidget {
  final AuthService service;
  final AuthMode initialMode;

  const AuthPhoneScreen({
    super.key,
    required this.service,
    this.initialMode = AuthMode.signIn,
  });

  @override
  State<AuthPhoneScreen> createState() => _AuthPhoneScreenState();
}

class _AuthPhoneScreenState extends State<AuthPhoneScreen> {
  final _number = TextEditingController();
  late AuthMode _mode = widget.initialMode;
  bool _showError = false;
  bool _busy = false;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final digits = IndianMobile.digits(_number.text);
    if (digits == null) {
      setState(() => _showError = true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _showError = false;
      _busy = true;
    });
    final sent = await widget.service.sendCode(
      '${IndianMobile.countryCode}$digits',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!sent) {
      messenger.showSnackBar(SnackBar(content: Text(t.authSendFailed)));
      return;
    }
    // "Change mobile number" on the next screen comes back here with the
    // number still filled in.
    await navigator.push(
      MaterialPageRoute(
        builder: (_) => AuthCodeScreen(
          service: widget.service,
          mode: _mode,
          phoneDigits: digits,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final register = _mode == AuthMode.register;
    return AuthPage(
      service: widget.service,
      image: register
          ? 'assets/images/auth/auth_register.webp'
          : 'assets/images/auth/auth_phone.webp',
      imageLabel: register ? t.authImageRegister : t.authImagePhone,
      title: register ? t.authRegisterTitle : t.authWelcomeTitle,
      subtitle: register ? t.authRegisterSubtitle : t.authWelcomeSubtitle,
      children: [
        TextField(
          controller: _number,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9 +\-]')),
            LengthLimitingTextInputFormatter(16),
          ],
          style: const TextStyle(fontSize: 20, letterSpacing: 1),
          decoration: InputDecoration(
            labelText: t.authMobileLabel,
            hintText: t.authMobileHint,
            errorText: _showError ? t.authMobileInvalid : null,
            errorMaxLines: 3,
            prefixIcon: const _CountryCode(),
          ),
          onChanged: (_) {
            if (_showError) setState(() => _showError = false);
          },
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 16),
        AuthMainButton(
          label: register ? t.authSendCode : t.authContinue,
          busy: _busy,
          onPressed: _submit,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                t.authOr,
                style: const TextStyle(color: AppColors.inkSoft),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _busy
                ? null
                : () => setState(() {
                    _mode = register ? AuthMode.signIn : AuthMode.register;
                    _showError = false;
                  }),
            child: Text(
              register ? t.authHaveAccount : t.authNewUser,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const ExcludeSemantics(
              child: Icon(
                Icons.verified_user,
                size: 18,
                color: AppColors.sageDeep,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                t.authNumberUse,
                style: const TextStyle(fontSize: 14, color: AppColors.inkSoft),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// "+91" at the start of the number field, with a thin divider.
class _CountryCode extends StatelessWidget {
  const _CountryCode();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 14, right: 10),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          IndianMobile.countryCode,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(width: 10),
        Container(width: 1, height: 28, color: AppColors.border),
      ],
    ),
  );
}

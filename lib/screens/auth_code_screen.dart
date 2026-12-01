import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../logic/auth_service.dart';
import '../logic/indian_mobile.dart';
import '../theme/app_theme.dart';
import 'auth_page.dart';
import 'auth_profile_screen.dart';

/// Second sign-in screen: the 6-digit code from the SMS, a resend timer
/// and a way back to change the number.
class AuthCodeScreen extends StatefulWidget {
  final AuthService service;
  final AuthMode mode;

  /// The 10-digit number the code was sent to.
  final String phoneDigits;

  const AuthCodeScreen({
    super.key,
    required this.service,
    required this.mode,
    required this.phoneDigits,
  });

  static const int codeLength = 6;

  @override
  State<AuthCodeScreen> createState() => _AuthCodeScreenState();
}

class _AuthCodeScreenState extends State<AuthCodeScreen> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _secondsLeft = 0;
  String? _error;
  bool _busy = false;

  String get _phone => '${IndianMobile.countryCode}${widget.phoneDigits}';

  @override
  void initState() {
    super.initState();
    _startTimer();
    _code.addListener(() => setState(() {}));
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = widget.service.resendWait.inSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  static String _clock(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  Future<void> _resend() async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final sent = await widget.service.sendCode(_phone);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = null;
    });
    if (!sent) {
      messenger.showSnackBar(SnackBar(content: Text(t.authSendFailed)));
      return;
    }
    _code.clear();
    _startTimer();
    messenger.showSnackBar(SnackBar(content: Text(t.authResent)));
  }

  Future<void> _verify() async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final code = _code.text;
    if (code.length != AuthCodeScreen.codeLength) {
      setState(() => _error = t.authCodeInvalid);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await widget.service.checkCode(_phone, code);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case CodeCheck.ok:
        _timer?.cancel();
        if (widget.mode == AuthMode.register) {
          navigator.push(
            MaterialPageRoute(
              builder: (_) => AuthProfileScreen(service: widget.service),
            ),
          );
        } else {
          AuthDoneScreen.open(navigator, widget.service);
        }
      case CodeCheck.wrongCode:
        setState(() => _error = t.authCodeWrong);
      case CodeCheck.failed:
        messenger.showSnackBar(SnackBar(content: Text(t.authSendFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AuthPage(
      service: widget.service,
      image: 'assets/images/auth/auth_code.webp',
      imageLabel: t.authImageCode,
      title: t.authCodeTitle,
      subtitle: t.authCodeSentTo(IndianMobile.display(widget.phoneDigits)),
      children: [
        _CodeBoxes(
          controller: _code,
          focusNode: _focus,
          label: t.authCodeLabel,
          hasError: _error != null,
          onCompleted: _verify,
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.danger, fontSize: 15),
          ),
        ],
        const SizedBox(height: 12),
        Center(
          child: _secondsLeft > 0
              ? Text(
                  t.authResendIn(_clock(_secondsLeft)),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.inkSoft,
                  ),
                )
              : TextButton(
                  onPressed: _busy ? null : _resend,
                  child: Text(
                    t.authResend,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
        ),
        const SizedBox(height: 12),
        AuthMainButton(label: t.authVerify, busy: _busy, onPressed: _verify),
        const SizedBox(height: 8),
        Center(
          child: TextButton.icon(
            icon: const Icon(Icons.edit, size: 18),
            label: Text(
              t.authChangeNumber,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}

/// Six boxes showing the code. Underneath is one ordinary text field, so
/// typing, pasting, deleting, SMS code autofill and screen readers all work
/// as usual.
class _CodeBoxes extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final bool hasError;
  final VoidCallback onCompleted;

  const _CodeBoxes({
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.hasError,
    required this.onCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final code = controller.text;
    final active = focusNode.hasFocus
        ? code.length.clamp(0, AuthCodeScreen.codeLength - 1)
        : -1;
    return Stack(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < AuthCodeScreen.codeLength; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 0.85,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          width: i == active ? 2.5 : 1.5,
                          color: hasError
                              ? AppColors.danger
                              : i == active
                              ? AppColors.sageDeep
                              : AppColors.outline,
                        ),
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(6),
                      child: FittedBox(
                        child: Text(
                          i < code.length ? code[i] : '',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            alwaysIncludeSemantics: true,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: true,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.oneTimeCode],
              showCursor: false,
              enableInteractiveSelection: false,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(AuthCodeScreen.codeLength),
              ],
              decoration: InputDecoration(
                labelText: label,
                border: InputBorder.none,
                filled: false,
              ),
              onSubmitted: (_) => onCompleted(),
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../data/content_translations.dart';
import '../data/warning_content.dart';
import '../l10n/app_localizations.dart';
import '../logic/app_lock.dart';
import '../logic/phone_actions.dart';
import '../theme/app_theme.dart';

/// Puts the lock screen over the whole app while [AppLock.locked] is true.
/// The screens underneath keep their state (a half-typed form survives)
/// but are hidden, cannot be touched and are not read by screen readers.
class AppLockGate extends StatefulWidget {
  final Widget child;
  const AppLockGate({super.key, required this.child});

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> {
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(
      onHide: AppLock.appLeft,
      onShow: AppLock.appReturned,
    );
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppLock.locked,
      builder: (context, locked, _) => Stack(
        children: [
          Offstage(
            offstage: locked,
            child: TickerMode(enabled: !locked, child: widget.child),
          ),
          if (locked) const Positioned.fill(child: AppLockScreen()),
        ],
      ),
    );
  }
}

class AppLockScreen extends StatefulWidget {
  const AppLockScreen({super.key});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    // Ask once straight away, so most of the time she only sees the
    // phone's own prompt.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _unlock();
    });
  }

  Future<void> _unlock() async {
    if (_busy) return;
    final t = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _message = null;
    });
    final r = await AppLock.unlock(t.lockReason);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (r == UnlockResult.noScreenLock) _message = t.lockNoScreenLockNow;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                const ExcludeSemantics(
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.sageSoft,
                    child: Icon(
                      Icons.lock_outline,
                      size: 40,
                      color: AppColors.sageDeep,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  t.lockTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  t.lockBody,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.inkSoft,
                  ),
                ),
                if (_message != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _message!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: _busy ? null : _unlock,
                  icon: const Icon(Icons.lock_open),
                  label: Text(t.lockUnlock),
                ),
                const SizedBox(height: 32),
                // Help is never behind the lock.
                Card(
                  color: AppColors.dangerBg,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.warnGetHelp,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          contentText(context, WarningContent.emergencyMessage),
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.danger,
                            foregroundColor: AppColors.white,
                          ),
                          onPressed: () =>
                              PhoneActions.dial(WarningContent.emergencyNumber),
                          icon: const Icon(Icons.call),
                          label: Text(
                            t.lockCallEmergency(WarningContent.emergencyNumber),
                          ),
                        ),
                      ],
                    ),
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

// Optional app lock (owner decision L3, 11 Nov 2026).
//
// Off by default. When on, GarbhMitra asks for the phone's own screen
// lock (PIN, pattern, password or fingerprint) when it opens and when the
// user comes back after 5 minutes or more away. GarbhMitra never sees or
// stores the PIN; the phone checks it. The lock screen always offers the
// emergency number, so help is never behind a lock.
//
// For women who share a phone with family. A woman with no screen lock on
// her phone cannot switch it on.

import 'package:flutter/widgets.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum UnlockResult {
  /// The phone confirmed it is her.
  ok,

  /// She cancelled or the check failed; stay as before.
  failed,

  /// The phone has no screen lock (PIN, pattern, password) set.
  noScreenLock,
}

/// Asks the phone to check its owner. Replaced in tests.
abstract class DeviceAuth {
  Future<UnlockResult> check(String reason);
}

/// The real check: the phone's own lock screen or fingerprint.
class PhoneDeviceAuth implements DeviceAuth {
  const PhoneDeviceAuth();

  @override
  Future<UnlockResult> check(String reason) async {
    try {
      final ok = await LocalAuthentication().authenticate(
        localizedReason: reason,
        // The phone's PIN or pattern always works, not only fingerprints.
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      return ok ? UnlockResult.ok : UnlockResult.failed;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.noCredentialsSet => UnlockResult.noScreenLock,
        _ => UnlockResult.failed,
      };
    } catch (_) {
      return UnlockResult.failed;
    }
  }
}

class AppLock {
  static const String _key = 'app_lock_v1';

  /// How long the app may be away before it locks again.
  static const Duration timeout = Duration(minutes: 5);

  /// Replaced in tests.
  static DeviceAuth auth = const PhoneDeviceAuth();

  /// Replaced in tests.
  static DateTime Function() now = DateTime.now;

  /// Whether the user switched the lock on.
  static final ValueNotifier<bool> enabled = ValueNotifier<bool>(false);

  /// Whether the app is locked right now. The lock screen listens to this.
  static final ValueNotifier<bool> locked = ValueNotifier<bool>(false);

  static DateTime? _leftAt;
  static final _BackBlocker _blocker = _BackBlocker();
  static bool _installed = false;

  /// Call in main() before runApp: reads the setting, locks at start-up if
  /// it is on, and stops the Back button acting behind the lock screen.
  static Future<void> install() async {
    if (!_installed) {
      // Added before the app's own handler, so it is asked first.
      WidgetsBinding.instance.addObserver(_blocker);
      _installed = true;
    }
    await load(lockNow: true);
  }

  /// Reads the saved setting (for example after Restore).
  static Future<void> load({bool lockNow = false}) async {
    var on = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      on = prefs.getBool(_key) ?? false;
    } catch (_) {}
    enabled.value = on;
    locked.value = on && lockNow;
  }

  /// Saves the setting. Switching off also unlocks.
  static Future<void> setEnabled(bool on) async {
    final prefs = await SharedPreferences.getInstance();
    if (on) {
      await prefs.setBool(_key, true);
    } else {
      await prefs.remove(_key);
    }
    enabled.value = on;
    if (!on) locked.value = false;
  }

  /// After "Delete all my data": the setting was deleted too.
  static void reset() {
    enabled.value = false;
    locked.value = false;
    _leftAt = null;
  }

  /// Asks the phone to confirm it is her, and unlocks if so. If the phone
  /// no longer has any screen lock, the app lock cannot work, so it is
  /// switched off (only the phone's owner can remove its screen lock).
  static Future<UnlockResult> unlock(String reason) async {
    final r = await auth.check(reason);
    if (r == UnlockResult.ok) {
      locked.value = false;
    } else if (r == UnlockResult.noScreenLock) {
      await setEnabled(false);
    }
    return r;
  }

  /// The app went to the background.
  static void appLeft() => _leftAt ??= now();

  /// The app came back to the screen.
  static void appReturned() {
    final left = _leftAt;
    _leftAt = null;
    if (enabled.value && left != null && now().difference(left) >= timeout) {
      locked.value = true;
    }
  }

  @visibleForTesting
  static void debugReset() {
    auth = const PhoneDeviceAuth();
    now = DateTime.now;
    reset();
  }
}

/// While locked, the Back button does nothing (instead of closing screens
/// hidden behind the lock).
class _BackBlocker with WidgetsBindingObserver {
  @override
  Future<bool> didPopRoute() async => AppLock.locked.value;
}

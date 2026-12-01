// Which months of pregnancy she has ticked as "I received my ration".
// Her own note only; the app never checks it against anything.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'anganwadi_content.dart';

class RationLoadResult {
  /// Ticked months, 1..[AnganwadiContent.months].
  final Set<int> months;

  /// True if saved data could not be read (the screen locks editing).
  final bool hadProblem;
  const RationLoadResult(this.months, this.hadProblem);
}

class RationStore {
  static const String _key = 'anganwadi_ration_v1';
  static const String _stateKey = 'anganwadi_state_v1';

  /// The state she chose, or null (none chosen, or an unknown value).
  static Future<AnganwadiState?> loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_stateKey);
    for (final s in AnganwadiState.values) {
      if (s.name == raw) return s;
    }
    return null;
  }

  static Future<void> saveState(AnganwadiState? state) async {
    final prefs = await SharedPreferences.getInstance();
    if (state == null) {
      await prefs.remove(_stateKey);
    } else {
      await prefs.setString(_stateKey, state.name);
    }
  }

  static Future<RationLoadResult> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const RationLoadResult({}, false);
    try {
      final d = jsonDecode(raw);
      if (d is! List) return const RationLoadResult({}, true);
      final months = <int>{};
      var problem = false;
      for (final x in d) {
        if (x is int && x >= 1 && x <= AnganwadiContent.months) {
          months.add(x);
        } else {
          problem = true;
        }
      }
      return RationLoadResult(months, problem);
    } catch (_) {
      return const RationLoadResult({}, true);
    }
  }

  static Future<void> save(Set<int> months) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode((months.toList()..sort())));
  }
}

// Contraction timer records: when each contraction started and ended.
// Only times, to show a doctor, nurse or ASHA worker. The app never says
// when to go to hospital (that advice must come from her own carers, or,
// later, from clinically reviewed wording).

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class Contraction {
  final DateTime start;

  /// Null while the contraction is still being timed.
  final DateTime? end;

  const Contraction(this.start, [this.end]);

  Duration? get length => end?.difference(start);

  Map<String, dynamic> toJson() => {
    's': start.toIso8601String(),
    if (end != null) 'e': end!.toIso8601String(),
  };

  static Contraction? fromJson(Object? j) {
    if (j is! Map) return null;
    final s = DateTime.tryParse('${j['s']}');
    final e = j['e'] == null ? null : DateTime.tryParse('${j['e']}');
    if (s == null || (j['e'] != null && e == null)) return null;
    if (e != null && e.isBefore(s)) return null;
    return Contraction(s, e);
  }
}

class ContractionLoadResult {
  final List<Contraction> entries; // oldest first
  final bool hadProblem;
  const ContractionLoadResult(this.entries, this.hadProblem);
}

class ContractionStore {
  static const String _key = 'contractions_v1';

  /// Keeps the list small: only the latest ones matter.
  static const int maxKept = 200;

  static Future<ContractionLoadResult> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const ContractionLoadResult([], false);
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const ContractionLoadResult([], true);
      final out = <Contraction>[];
      var problem = false;
      for (final item in decoded) {
        final c = Contraction.fromJson(item);
        if (c == null) {
          problem = true;
        } else {
          out.add(c);
        }
      }
      out.sort((a, b) => a.start.compareTo(b.start));
      return ContractionLoadResult(out, problem);
    } catch (_) {
      return const ContractionLoadResult([], true);
    }
  }

  static Future<void> save(List<Contraction> entries) async {
    final kept = entries.length > maxKept
        ? entries.sublist(entries.length - maxKept)
        : entries;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(kept.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

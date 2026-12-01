import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'medication_entry.dart';

/// Result of loading. If hadProblem is true, some saved data could not be
/// read. The screen must tell the user, and must not silently overwrite it.
class MedicationLoadResult {
  final List<MedicationEntry> entries;
  final bool hadProblem;
  const MedicationLoadResult(this.entries, this.hadProblem);
}

class MedicationStore {
  static const String _key = 'medication_entries_v1';

  static Future<MedicationLoadResult> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const MedicationLoadResult([], false);

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const MedicationLoadResult([], true);

      final entries = <MedicationEntry>[];
      var problem = false;
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final e = MedicationEntry.fromJson(item);
          final error = MedicationEntry.validate(
              name: e.name, instructions: e.instructions);
          if (error == null) {
            entries.add(e);
          } else {
            problem = true;
          }
        } else {
          problem = true;
        }
      }
      return MedicationLoadResult(entries, problem);
    } catch (_) {
      return const MedicationLoadResult([], true);
    }
  }

  static Future<void> save(List<MedicationEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(_key, text);
  }
}
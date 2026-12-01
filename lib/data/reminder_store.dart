import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'reminder_entry.dart';

/// If hadProblem is true, some saved reminders could not be read.
/// The screen must tell the user, and must not silently overwrite them.
class ReminderLoadResult {
  final List<ReminderEntry> entries;
  final bool hadProblem;
  const ReminderLoadResult(this.entries, this.hadProblem);
}

class ReminderStore {
  static const String _key = 'reminder_entries_v1';

  static Future<ReminderLoadResult> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const ReminderLoadResult([], false);

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const ReminderLoadResult([], true);

      final entries = <ReminderEntry>[];
      var problem = false;
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final e = ReminderEntry.fromJson(item);
          if (e.isValid) {
            entries.add(e);
          } else {
            problem = true;
          }
        } else {
          problem = true;
        }
      }
      return ReminderLoadResult(entries, problem);
    } catch (_) {
      return const ReminderLoadResult([], true);
    }
  }

  static Future<void> save(List<ReminderEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(_key, text);
  }
}
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'appointment.dart';

/// If hadProblem is true, some saved appointments could not be read.
/// The screen must tell the user, and must not silently overwrite them.
class AppointmentLoadResult {
  final List<Appointment> entries;
  final bool hadProblem;
  const AppointmentLoadResult(this.entries, this.hadProblem);
}

class AppointmentStore {
  static const String _key = 'appointments_v1';

  static Future<AppointmentLoadResult> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const AppointmentLoadResult([], false);

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const AppointmentLoadResult([], true);

      final entries = <Appointment>[];
      var problem = false;
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final a = Appointment.fromJson(item);
          if (a.isValid) {
            entries.add(a);
          } else {
            problem = true;
          }
        } else {
          problem = true;
        }
      }
      return AppointmentLoadResult(entries, problem);
    } catch (_) {
      return const AppointmentLoadResult([], true);
    }
  }

  static Future<void> save(List<Appointment> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(_key, text);
  }
}

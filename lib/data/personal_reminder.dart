// A daily reminder the user sets for themself (water, a rest break, a walk, or
// their own words). The app never decides how often or how much; it only
// repeats the time the user chose.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'reminder_entry.dart';

// Names are saved on the phone: never rename them. `walk` was added 10 Nov 2026.
enum PersonalReminderKind { water, restBreak, walk, custom }

class PersonalReminder {
  /// Positive whole number. Also the Android notification id.
  final int id;
  final PersonalReminderKind kind;

  /// The user's own words. Only used when kind is custom.
  final String? label;
  final int hour;
  final int minute;
  final bool enabled;

  static const int maxLabelLength = 40;

  const PersonalReminder({
    required this.id,
    required this.kind,
    this.label,
    required this.hour,
    required this.minute,
    this.enabled = true,
  });

  static int newId() => ReminderEntry.newId();

  bool get isValid =>
      id > 0 &&
      ReminderEntry.validateTime(hour: hour, minute: minute) == null &&
      (kind != PersonalReminderKind.custom ||
          (label != null && label!.trim().isNotEmpty));

  PersonalReminder copyWith({bool? enabled}) => PersonalReminder(
    id: id,
    kind: kind,
    label: label,
    hour: hour,
    minute: minute,
    enabled: enabled ?? this.enabled,
  );

  /// Trims and shortens the user's own words for a custom reminder.
  static String cleanLabel(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.length <= maxLabelLength) return cleaned;
    return cleaned.substring(0, maxLabelLength).trim();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'label': label,
    'hour': hour,
    'minute': minute,
    'enabled': enabled,
  };

  factory PersonalReminder.fromJson(Map<String, dynamic> json) {
    final kindName = json['kind'] as String?;
    return PersonalReminder(
      id: (json['id'] as num?)?.toInt() ?? -1,
      // An unknown kind becomes custom with no label, which isValid rejects.
      kind: PersonalReminderKind.values.firstWhere(
        (k) => k.name == kindName,
        orElse: () => PersonalReminderKind.custom,
      ),
      label: json['label'] as String?,
      hour: (json['hour'] as num?)?.toInt() ?? -1,
      minute: (json['minute'] as num?)?.toInt() ?? -1,
      enabled: (json['enabled'] as bool?) ?? true,
    );
  }
}

/// If hadProblem is true, some saved reminders could not be read.
/// The screen must tell the user, and must not silently overwrite them.
class PersonalReminderLoadResult {
  final List<PersonalReminder> entries;
  final bool hadProblem;
  const PersonalReminderLoadResult(this.entries, this.hadProblem);
}

class PersonalReminderStore {
  static const String _key = 'personal_reminders_v1';

  static Future<PersonalReminderLoadResult> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const PersonalReminderLoadResult([], false);
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const PersonalReminderLoadResult([], true);
      final entries = <PersonalReminder>[];
      var problem = false;
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final r = PersonalReminder.fromJson(item);
          if (r.isValid) {
            entries.add(r);
          } else {
            problem = true;
          }
        } else {
          problem = true;
        }
      }
      return PersonalReminderLoadResult(entries, problem);
    } catch (_) {
      return const PersonalReminderLoadResult([], true);
    }
  }

  static Future<void> save(List<PersonalReminder> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }
}

// "Working days": the days a working woman chooses, and water / break /
// walk reminders that ring only on those days. The app never decides how
// often she should drink, rest or walk; it only repeats the days and times
// she chose. Saved on the phone only.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'personal_reminder.dart';
import 'reminder_entry.dart';

/// One reminder for working days. Only water, break and walk are allowed
/// (no custom words), so the notification wording stays fixed.
class WorkReminder {
  /// Small positive number (1..[maxSlot]) that names this reminder. The
  /// Android notification ids are made from it (see [notificationId]).
  final int slot;
  final PersonalReminderKind kind;
  final int hour;
  final int minute;
  final bool enabled;

  static const int maxSlot = 1000;

  const WorkReminder({
    required this.slot,
    required this.kind,
    required this.hour,
    required this.minute,
    this.enabled = true,
  });

  /// One Android notification per weekday (1 = Monday ... 7 = Sunday).
  /// Kept far from the ids other reminders use.
  static int notificationId(int slot, int weekday) =>
      800000000 + slot * 8 + weekday;

  bool get isValid =>
      slot >= 1 &&
      slot <= maxSlot &&
      kind != PersonalReminderKind.custom &&
      ReminderEntry.validateTime(hour: hour, minute: minute) == null;

  WorkReminder copyWith({bool? enabled}) => WorkReminder(
    slot: slot,
    kind: kind,
    hour: hour,
    minute: minute,
    enabled: enabled ?? this.enabled,
  );

  Map<String, dynamic> toJson() => {
    'slot': slot,
    'kind': kind.name,
    'hour': hour,
    'minute': minute,
    'enabled': enabled,
  };

  factory WorkReminder.fromJson(Map<String, dynamic> json) {
    final kindName = json['kind'] as String?;
    return WorkReminder(
      slot: (json['slot'] as num?)?.toInt() ?? -1,
      kind: PersonalReminderKind.values.firstWhere(
        (k) => k.name == kindName,
        orElse: () => PersonalReminderKind.custom,
      ),
      hour: (json['hour'] as num?)?.toInt() ?? -1,
      minute: (json['minute'] as num?)?.toInt() ?? -1,
      enabled: (json['enabled'] as bool?) ?? true,
    );
  }
}

class WorkMode {
  /// Working weekdays: 1 = Monday ... 7 = Sunday.
  final Set<int> days;
  final List<WorkReminder> reminders;

  const WorkMode({this.days = const {}, this.reminders = const []});

  bool get isEmpty => days.isEmpty && reminders.isEmpty;

  /// The lowest unused slot, or null if all are used.
  int? get freeSlot {
    final used = reminders.map((r) => r.slot).toSet();
    for (var s = 1; s <= WorkReminder.maxSlot; s++) {
      if (!used.contains(s)) return s;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    'days': (days.toList()..sort()),
    'reminders': reminders.map((r) => r.toJson()).toList(),
  };
}

class WorkModeLoadResult {
  final WorkMode mode;

  /// True if saved data could not be read. The screen must say so and must
  /// not overwrite it silently.
  final bool hadProblem;
  const WorkModeLoadResult(this.mode, this.hadProblem);
}

class WorkModeStore {
  static const String _key = 'work_mode_v1';

  static Future<WorkModeLoadResult> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const WorkModeLoadResult(WorkMode(), false);
    try {
      final d = jsonDecode(raw);
      if (d is! Map<String, dynamic>) {
        return const WorkModeLoadResult(WorkMode(), true);
      }
      var problem = false;
      final days = <int>{};
      final rawDays = d['days'];
      if (rawDays is List) {
        for (final x in rawDays) {
          if (x is int && x >= 1 && x <= 7) {
            days.add(x);
          } else {
            problem = true;
          }
        }
      } else if (rawDays != null) {
        problem = true;
      }
      final reminders = <WorkReminder>[];
      final slots = <int>{};
      final rawReminders = d['reminders'];
      if (rawReminders is List) {
        for (final item in rawReminders) {
          if (item is Map<String, dynamic>) {
            final r = WorkReminder.fromJson(item);
            if (r.isValid && slots.add(r.slot)) {
              reminders.add(r);
            } else {
              problem = true;
            }
          } else {
            problem = true;
          }
        }
      } else if (rawReminders != null) {
        problem = true;
      }
      return WorkModeLoadResult(
        WorkMode(days: days, reminders: reminders),
        problem,
      );
    } catch (_) {
      return const WorkModeLoadResult(WorkMode(), true);
    }
  }

  static Future<void> save(WorkMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(mode.toJson()));
  }
}

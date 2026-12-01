// Backup and restore of everything GarbhMitra saved on this phone
// (CLAUDE.md "Needs the project owner" item 4: data lives only on the phone).
//
// The backup is a plain JSON file that the USER saves wherever they choose
// (phone storage, a pen drive, their own Google Drive). The app never sends
// it anywhere itself.
//
// Safety rule: after a restore, every reminder is switched OFF, because the
// phone's alarms are not part of the file. The user switches on the ones
// they need, which schedules them again with the current wording. A
// medicine reminder that looks "on" but never rings would be dangerous.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/appointment.dart';
import '../data/appointment_store.dart';
import '../data/personal_reminder.dart';
import '../data/reminder_store.dart';
import '../data/work_mode.dart';
import 'notification_service.dart';

enum BackupProblem {
  /// Not a GarbhMitra backup file (or not JSON at all).
  notBackup,

  /// Made by a newer version of the app that this version cannot read.
  newerVersion,

  /// It looks like a backup but parts are damaged.
  damaged,
}

/// The result of reading a backup file.
class BackupReadResult {
  final Map<String, Object> values;
  final DateTime? createdAt;
  final BackupProblem? problem;

  const BackupReadResult._(this.values, this.createdAt, this.problem);

  bool get ok => problem == null;
}

class Backup {
  static const String appName = 'GarbhMitra';
  static const int formatVersion = 1;

  /// Builds the backup text from everything the app has saved.
  static Future<String> create({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    final data = <String, Object>{};
    final keys = prefs.getKeys().toList()..sort();
    for (final key in keys) {
      final v = prefs.get(key);
      if (v is bool) {
        data[key] = {'t': 'b', 'v': v};
      } else if (v is int) {
        data[key] = {'t': 'i', 'v': v};
      } else if (v is double) {
        data[key] = {'t': 'd', 'v': v};
      } else if (v is String) {
        data[key] = {'t': 's', 'v': v};
      } else if (v is List<String>) {
        data[key] = {'t': 'l', 'v': v};
      }
    }
    return const JsonEncoder.withIndent(' ').convert({
      'app': appName,
      'format': formatVersion,
      'createdAt': (now ?? DateTime.now()).toIso8601String(),
      'data': data,
    });
  }

  /// A file name such as garbhmitra-backup-2026-11-10.json
  static String fileName(DateTime now) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'garbhmitra-backup-${now.year}-${two(now.month)}-${two(now.day)}'
        '.json';
  }

  /// Reads backup text. Never throws.
  static BackupReadResult read(String text) {
    Object? decoded;
    try {
      decoded = jsonDecode(text);
    } catch (_) {
      return const BackupReadResult._({}, null, BackupProblem.notBackup);
    }
    if (decoded is! Map || decoded['app'] != appName) {
      return const BackupReadResult._({}, null, BackupProblem.notBackup);
    }
    final format = decoded['format'];
    if (format is! int) {
      return const BackupReadResult._({}, null, BackupProblem.damaged);
    }
    if (format > formatVersion) {
      return const BackupReadResult._({}, null, BackupProblem.newerVersion);
    }
    final createdText = decoded['createdAt'];
    final createdAt = createdText is String
        ? DateTime.tryParse(createdText)
        : null;
    final data = decoded['data'];
    if (data is! Map) {
      return BackupReadResult._({}, createdAt, BackupProblem.damaged);
    }
    final values = <String, Object>{};
    for (final entry in data.entries) {
      final key = entry.key;
      final item = entry.value;
      if (key is! String || item is! Map) {
        return BackupReadResult._({}, createdAt, BackupProblem.damaged);
      }
      final t = item['t'];
      final v = item['v'];
      final Object? value = switch (t) {
        'b' when v is bool => v,
        'i' when v is int => v,
        'd' when v is num => v.toDouble(),
        's' when v is String => v,
        'l' when v is List && v.every((x) => x is String) =>
          v.cast<String>().toList(),
        _ => null,
      };
      if (value == null) {
        return BackupReadResult._({}, createdAt, BackupProblem.damaged);
      }
      values[key] = value;
    }
    return BackupReadResult._(values, createdAt, null);
  }

  /// Replaces everything saved on this phone with [values] (from [read]).
  /// Cancels all scheduled notifications first and switches every reminder
  /// off afterwards (see the safety rule at the top of this file).
  static Future<void> restore(
    Map<String, Object> values, {
    Future<void> Function() cancelNotifications = NotificationService.cancelAll,
  }) async {
    await cancelNotifications();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    for (final e in values.entries) {
      final v = e.value;
      if (v is bool) {
        await prefs.setBool(e.key, v);
      } else if (v is int) {
        await prefs.setInt(e.key, v);
      } else if (v is double) {
        await prefs.setDouble(e.key, v);
      } else if (v is String) {
        await prefs.setString(e.key, v);
      } else if (v is List<String>) {
        await prefs.setStringList(e.key, v);
      }
    }
    await _switchOffReminders();
  }

  static Future<void> _switchOffReminders() async {
    // Unreadable sections are left untouched: their screens already lock
    // editing and say so, and nothing is scheduled for them.
    final meds = await ReminderStore.load();
    if (!meds.hadProblem && meds.entries.isNotEmpty) {
      await ReminderStore.save([
        for (final r in meds.entries) r.copyWith(enabled: false),
      ]);
    }
    final personal = await PersonalReminderStore.load();
    if (!personal.hadProblem && personal.entries.isNotEmpty) {
      await PersonalReminderStore.save([
        for (final r in personal.entries) r.copyWith(enabled: false),
      ]);
    }
    final work = await WorkModeStore.load();
    if (!work.hadProblem && work.mode.reminders.isNotEmpty) {
      await WorkModeStore.save(
        WorkMode(
          days: work.mode.days,
          reminders: [
            for (final r in work.mode.reminders) r.copyWith(enabled: false),
          ],
        ),
      );
    }
    final appts = await AppointmentStore.load();
    if (!appts.hadProblem && appts.entries.isNotEmpty) {
      await AppointmentStore.save([
        for (final a in appts.entries)
          Appointment(
            id: a.id,
            title: a.title,
            when: a.when,
            place: a.place,
            notes: a.notes,
            reminder: AppointmentReminder.none,
            notificationId: a.notificationId,
          ),
      ]);
    }
  }
}

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/reminder_entry.dart';
import 'reminder_schedule.dart';

/// Talks to Android. Callers pass the finished notification text, built
/// from translations by ReminderText (medicines) or
/// AppointmentReminderLogic (appointments), so it never contains
/// instructions, doses or private notes.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static Future<void> _ensureReady() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    // India-first MVP: India uses one time zone. Revisit before supporting
    // users in other countries.
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@drawable/ic_notification'),
    );
    await _plugin.initialize(settings: settings);
    _ready = true;
  }

  /// Asks Android for permission to show notifications.
  /// Returns false if the user said no, or if it could not be checked.
  static Future<bool> requestPermission() async {
    try {
      await _ensureReady();
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final granted = await android?.requestNotificationsPermission();
      return granted == true;
    } catch (_) {
      return false;
    }
  }

  /// Schedules a daily reminder. Returns false if it could not be set.
  static Future<bool> schedule({
    required ReminderEntry reminder,
    required String title,
    required String body,
  }) async {
    try {
      await _ensureReady();
      final now = tz.TZDateTime.now(tz.local);
      final next = ReminderSchedule.nextOccurrence(
        now,
        reminder.hour,
        reminder.minute,
      );
      final when = tz.TZDateTime(
        tz.local,
        next.year,
        next.month,
        next.day,
        next.hour,
        next.minute,
      );

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'medicine_reminders',
          'Medicine reminders',
          channelDescription: 'Reminders you set for your medicine list',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );

      await _plugin.zonedSchedule(
        id: reminder.id,
        title: title,
        body: body,
        scheduledDate: when,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> cancel(int id) async {
    try {
      await _ensureReady();
      await _plugin.cancel(id: id);
    } catch (_) {
      // Nothing more to do. The caller already removed the saved reminder.
    }
  }

  /// Marks appointment notifications so they can be told apart from
  /// medicine reminders (which have no payload).
  static const String appointmentPayload = 'appointment';

  /// Marks personal (water / break / own words) daily reminders.
  static const String personalPayload = 'personal';

  /// Schedules a daily personal reminder at hour:minute.
  /// Returns false if it could not be set.
  static Future<bool> scheduleDailyPersonal({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    try {
      await _ensureReady();
      final now = tz.TZDateTime.now(tz.local);
      final next = ReminderSchedule.nextOccurrence(now, hour, minute);
      final when = tz.TZDateTime(
        tz.local,
        next.year,
        next.month,
        next.day,
        next.hour,
        next.minute,
      );

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'personal_reminders',
          'Personal reminders',
          channelDescription: 'Daily reminders you set for yourself',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      );

      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: when,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: personalPayload,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Marks reminders for working days.
  static const String workPayload = 'work';

  /// Schedules a reminder that repeats every week on [weekday]
  /// (1 = Monday ... 7 = Sunday) at hour:minute.
  /// Returns false if it could not be set.
  static Future<bool> scheduleWeeklyWork({
    required int id,
    required String title,
    required String body,
    required int weekday,
    required int hour,
    required int minute,
  }) async {
    try {
      await _ensureReady();
      final now = tz.TZDateTime.now(tz.local);
      final next = ReminderSchedule.nextWeekdayOccurrence(
        now,
        weekday,
        hour,
        minute,
      );
      final when = tz.TZDateTime(
        tz.local,
        next.year,
        next.month,
        next.day,
        next.hour,
        next.minute,
      );

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'work_reminders',
          'Working day reminders',
          channelDescription: 'Reminders you set for your working days',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      );

      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: when,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: workPayload,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Cancels working-day reminders only.
  static Future<void> cancelAllWorkReminders() async {
    try {
      await _ensureReady();
      final pending = await _plugin.pendingNotificationRequests();
      for (final p in pending) {
        if (p.payload == workPayload) await _plugin.cancel(id: p.id);
      }
    } catch (_) {
      // Nothing more to do.
    }
  }

  /// Cancels personal reminders only.
  /// Used when clearing unreadable personal reminder data.
  static Future<void> cancelAllPersonalReminders() async {
    try {
      await _ensureReady();
      final pending = await _plugin.pendingNotificationRequests();
      for (final p in pending) {
        if (p.payload == personalPayload) await _plugin.cancel(id: p.id);
      }
    } catch (_) {
      // Nothing more to do.
    }
  }

  /// Schedules a one-time reminder at [when] (local time).
  /// Returns false if it could not be set.
  static Future<bool> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required DateTime when,
  }) async {
    try {
      await _ensureReady();
      final at = tz.TZDateTime(
        tz.local,
        when.year,
        when.month,
        when.day,
        when.hour,
        when.minute,
      );
      if (!at.isAfter(tz.TZDateTime.now(tz.local))) return false;

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'appointment_reminders',
          'Appointment reminders',
          channelDescription: 'Reminders you set for your appointments',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );

      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: at,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: appointmentPayload,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Cancels medicine reminders only (they have no payload), leaving
  /// appointment and personal reminders alone.
  /// Used when clearing unreadable medicine data.
  static Future<void> cancelAllMedicineReminders() async {
    try {
      await _ensureReady();
      final pending = await _plugin.pendingNotificationRequests();
      for (final p in pending) {
        if (p.payload == null || p.payload!.isEmpty) {
          await _plugin.cancel(id: p.id);
        }
      }
    } catch (_) {
      // Nothing more to do.
    }
  }

  /// Cancels appointment reminders only.
  /// Used when clearing unreadable appointment data.
  static Future<void> cancelAllAppointmentReminders() async {
    try {
      await _ensureReady();
      final pending = await _plugin.pendingNotificationRequests();
      for (final p in pending) {
        if (p.payload == appointmentPayload) await _plugin.cancel(id: p.id);
      }
    } catch (_) {
      // Nothing more to do.
    }
  }

  /// Cancels every scheduled notification from this app.
  /// Used only by "Delete all my data".
  static Future<void> cancelAll() async {
    try {
      await _ensureReady();
      await _plugin.cancelAll();
    } catch (_) {
      // Nothing more to do.
    }
  }
}

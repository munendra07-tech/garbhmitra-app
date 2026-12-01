// An appointment the user has entered (for example an antenatal check-up).
// The app only RECORDS what the user enters. It never suggests when
// appointments should happen.

import 'reminder_entry.dart';

/// When to remind the user. Chosen by the user.
enum AppointmentReminder { none, dayBefore, hourBefore }

class Appointment {
  final String id;

  /// Short name, e.g. "Check-up at PHC". Shown in the reminder.
  final String title;

  /// Local date and time of the appointment.
  final DateTime when;
  final String? place;

  /// Private notes or questions to ask. Never shown in a notification.
  final String? notes;
  final AppointmentReminder reminder;

  /// Android notification id for this appointment's reminder.
  final int notificationId;

  const Appointment({
    required this.id,
    required this.title,
    required this.when,
    this.place,
    this.notes,
    this.reminder = AppointmentReminder.none,
    required this.notificationId,
  });

  static int newNotificationId() => ReminderEntry.newId();

  /// Returns an error message, or null if the input is acceptable.
  static String? validate({required String title, required DateTime? when}) {
    if (title.trim().isEmpty) {
      return 'Please enter what the appointment is for.';
    }
    if (when == null) return 'Please choose the date and time.';
    return null;
  }

  bool get isValid =>
      id.trim().isNotEmpty &&
      notificationId > 0 &&
      !hasUnreadableDate &&
      validate(title: title, when: when) == null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'when': when.toIso8601String(),
    'place': place,
    'notes': notes,
    'reminder': reminder.name,
    'notificationId': notificationId,
  };

  factory Appointment.fromJson(Map<String, dynamic> json) {
    final reminderName = json['reminder'] as String?;
    final reminder = AppointmentReminder.values.firstWhere(
      (r) => r.name == reminderName,
      orElse: () => AppointmentReminder.none,
    );
    final whenText = json['when'] as String?;
    return Appointment(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      // An unreadable date becomes time zero, which isValid rejects.
      when:
          (whenText == null ? null : DateTime.tryParse(whenText)) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      place: json['place'] as String?,
      notes: json['notes'] as String?,
      reminder: reminder,
      notificationId: (json['notificationId'] as num?)?.toInt() ?? -1,
    );
  }

  /// True if the saved date could not be read.
  bool get hasUnreadableDate => when.millisecondsSinceEpoch == 0;
}

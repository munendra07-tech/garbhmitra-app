// A reminder time chosen by the user for one medicine.
// The app never works out times itself. It only repeats what the user chose.

class ReminderEntry {
  /// Positive whole number. Also used as the Android notification id.
  final int id;
  final String medicationId;
  final int hour; // 0 to 23
  final int minute; // 0 to 59
  final bool enabled;

  const ReminderEntry({
    required this.id,
    required this.medicationId,
    required this.hour,
    required this.minute,
    this.enabled = true,
  });

  /// A new id between 1 and 2147483646 (fits Android's notification id).
  static int newId() =>
      (DateTime.now().microsecondsSinceEpoch % 2147483646) + 1;

  /// Returns an error message, or null if the time is acceptable.
  static String? validateTime({required int hour, required int minute}) {
    if (hour < 0 || hour > 23) return 'Hour must be between 0 and 23.';
    if (minute < 0 || minute > 59) return 'Minute must be between 0 and 59.';
    return null;
  }

  bool get isValid =>
      id > 0 &&
      medicationId.trim().isNotEmpty &&
      validateTime(hour: hour, minute: minute) == null;

  ReminderEntry copyWith({bool? enabled}) => ReminderEntry(
        id: id,
        medicationId: medicationId,
        hour: hour,
        minute: minute,
        enabled: enabled ?? this.enabled,
      );

  /// Used when a medicine is deleted, so its reminders go with it.
  static List<ReminderEntry> withoutMedication(
      List<ReminderEntry> all, String medicationId) {
    return all.where((r) => r.medicationId != medicationId).toList();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'medicationId': medicationId,
        'hour': hour,
        'minute': minute,
        'enabled': enabled,
      };

  factory ReminderEntry.fromJson(Map<String, dynamic> json) {
    return ReminderEntry(
      id: (json['id'] as num?)?.toInt() ?? -1,
      medicationId: (json['medicationId'] as String?) ?? '',
      hour: (json['hour'] as num?)?.toInt() ?? -1,
      minute: (json['minute'] as num?)?.toInt() ?? -1,
      enabled: (json['enabled'] as bool?) ?? true,
    );
  }
}
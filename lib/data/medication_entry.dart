// A medication the user has recorded.
// This app only RECORDS what the user enters. It never suggests, checks,
// or changes a medicine, dose or schedule.

/// How the user got this information.
enum InfoSource { copiedFromPrescription, toldByDoctor, other }

class MedicationEntry {
  final String id;
  final String name;

  /// Exactly as written on the prescription. Never edited by the app.
  final String instructions;

  /// Why it was prescribed, only if the doctor told the user.
  final String? reason;
  final String? prescribedBy;
  final InfoSource source;
  final DateTime? lastCheckedWithDoctor;
  final DateTime createdAt;

  const MedicationEntry({
    required this.id,
    required this.name,
    required this.instructions,
    this.reason,
    this.prescribedBy,
    this.source = InfoSource.other,
    this.lastCheckedWithDoctor,
    required this.createdAt,
  });

  /// Returns an error message, or null if the input is acceptable.
  static String? validate({
    required String name,
    required String instructions,
  }) {
    if (name.trim().isEmpty) {
      return 'Please enter the medicine name.';
    }
    if (instructions.trim().isEmpty) {
      return 'Please enter the instructions exactly as written on your '
          'prescription.';
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'instructions': instructions,
        'reason': reason,
        'prescribedBy': prescribedBy,
        'source': source.name,
        'lastCheckedWithDoctor': lastCheckedWithDoctor?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory MedicationEntry.fromJson(Map<String, dynamic> json) {
    final sourceName = json['source'] as String?;
    final source = InfoSource.values.firstWhere(
      (s) => s.name == sourceName,
      orElse: () => InfoSource.other,
    );
    final checked = json['lastCheckedWithDoctor'] as String?;
    final created = (json['createdAt'] as String?) ?? '';
    return MedicationEntry(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      instructions: (json['instructions'] as String?) ?? '',
      reason: json['reason'] as String?,
      prescribedBy: json['prescribedBy'] as String?,
      source: source,
      lastCheckedWithDoctor: checked == null ? null : DateTime.tryParse(checked),
      createdAt: DateTime.tryParse(created) ?? DateTime.now(),
    );
  }
}
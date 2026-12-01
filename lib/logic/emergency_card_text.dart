// Builds the words of the Emergency card from what the user typed. It adds
// nothing of its own: no hospital, no person, no advice. The only fixed line
// is the national emergency number, which comes from WarningContent.

import '../data/birth_plan.dart';
import '../data/warning_content.dart';
import '../l10n/app_localizations.dart';
import '../screens/birth_plan_screen.dart';

class EmergencyCardText {
  /// The labelled lines the user filled in, in a fixed order. Empty fields
  /// are left out.
  static List<(String label, String value)> details(
    AppLocalizations t,
    BirthPlan plan,
  ) {
    final all = [
      (t.planHospital, plan.hospital),
      (t.planHospitalAddress, plan.hospitalAddress),
      (t.planTransport, plan.transport),
      (t.planCompanion, plan.companion),
    ];
    return [
      for (final (label, value) in all)
        if (value.trim().isNotEmpty) (label, value.trim()),
    ];
  }

  /// "Name (role): number" for each saved number.
  static List<String> contactLines(
    AppLocalizations t,
    List<SavedContact> contacts,
  ) => [
    for (final c in contacts)
      '${c.name} (${BirthPlanScreen.roleName(t, c.role)}): ${c.phone}',
  ];

  /// Plain text for the share sheet. Always starts with the title and
  /// always includes the emergency number line.
  static String shareText(
    AppLocalizations t,
    BirthPlan plan,
    List<SavedContact> contacts,
  ) {
    final b = StringBuffer(t.emergencyCardTitle)
      ..writeln()
      ..writeln(t.warnEmergencyNumber(WarningContent.emergencyNumber));
    for (final (label, value) in details(t, plan)) {
      b.writeln('$label: $value');
    }
    final lines = contactLines(t, contacts);
    if (lines.isNotEmpty) {
      b.writeln(t.emergencyCardNumbers);
      for (final l in lines) {
        b.writeln(l);
      }
    }
    return b.toString().trimRight();
  }
}

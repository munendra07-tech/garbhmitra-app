import 'package:shared_preferences/shared_preferences.dart';

/// Which date the user entered.
enum DateKind { lmp, dueDate }

/// The pregnancy date the user chose. Kept only on this phone.
class PregnancyDateRecord {
  final DateKind kind;

  /// Date only (no time).
  final DateTime date;

  PregnancyDateRecord(this.kind, DateTime date)
    : date = DateTime(date.year, date.month, date.day);
}

/// If hadProblem is true, a saved date existed but could not be read.
/// The screen should tell the user and ask them to choose the date again.
class PregnancyDateLoadResult {
  final PregnancyDateRecord? record;
  final bool hadProblem;
  const PregnancyDateLoadResult(this.record, this.hadProblem);
}

class PregnancyDateStore {
  static const String _kindKey = 'pregnancy_date_kind_v1';
  static const String _dateKey = 'pregnancy_date_v1';

  static String _format(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static Future<PregnancyDateLoadResult> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final kindName = prefs.getString(_kindKey);
      final dateText = prefs.getString(_dateKey);
      if (kindName == null && dateText == null) {
        return const PregnancyDateLoadResult(null, false);
      }
      final kind = DateKind.values.where((k) => k.name == kindName).firstOrNull;
      final date = dateText == null ? null : DateTime.tryParse(dateText);
      if (kind == null || date == null) {
        return const PregnancyDateLoadResult(null, true);
      }
      return PregnancyDateLoadResult(PregnancyDateRecord(kind, date), false);
    } catch (_) {
      return const PregnancyDateLoadResult(null, true);
    }
  }

  static Future<void> save(PregnancyDateRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kindKey, record.kind.name);
    await prefs.setString(_dateKey, _format(record.date));
  }

  /// Removes the saved date from this phone.
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kindKey);
    await prefs.remove(_dateKey);
  }
}

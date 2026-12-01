// Words for a saved reading, shared by the readings screen and the doctor
// summary. Shows the numbers exactly as entered, with their unit, and never
// a judgement about them.

import '../data/reading.dart';
import '../l10n/app_localizations.dart';

class ReadingText {
  static String kindName(AppLocalizations t, ReadingKind k) => switch (k) {
    ReadingKind.bloodPressure => t.readingsKindBp,
    ReadingKind.bloodSugar => t.readingsKindSugar,
    ReadingKind.weight => t.readingsKindWeight,
    ReadingKind.other => t.readingsKindOther,
  };

  static String timingName(AppLocalizations t, SugarTiming s) => switch (s) {
    SugarTiming.fasting => t.readingsTimingFasting,
    SugarTiming.afterMeal => t.readingsTimingAfterMeal,
    SugarTiming.other => t.readingsTimingOther,
  };

  /// 62.0 -> "62", 62.5 -> "62.5".
  static String number(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(1);
  }

  static String value(AppLocalizations t, Reading r) => switch (r.kind) {
    ReadingKind.bloodPressure => t.readingsValueBp(
      r.systolic.toString(),
      r.diastolic.toString(),
    ),
    ReadingKind.bloodSugar => t.readingsValueSugar(
      number(r.sugar!),
      timingName(t, r.sugarTiming!),
    ),
    ReadingKind.weight => t.readingsValueWeight(number(r.weightKg!)),
    ReadingKind.other => t.readingsValueOther(r.label!, r.value!),
  };

  /// Reads a typed number; accepts "62.5" and "62,5". Null if not a number.
  static double? parse(String text) {
    final s = text.trim().replaceAll(',', '.');
    if (s.isEmpty) return null;
    return double.tryParse(s);
  }
}

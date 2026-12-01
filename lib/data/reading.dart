// "My readings": blood pressure, blood sugar, weight or another reading the
// user's OWN doctor asked her to take, saved exactly as she typed it.
//
// Safety rules (tested):
// - The app never says whether a reading is normal, high or low, and shows
//   no targets, colours or charts with ranges.
// - The number limits below only catch typing mistakes (for example 1200
//   instead of 120). They are not medical limits and are never shown as
//   such.
// - Kinds are saved by NAME: never rename them.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

enum ReadingKind { bloodPressure, bloodSugar, weight, other }

/// When a blood sugar reading was taken, as the user tells it.
enum SugarTiming { fasting, afterMeal, other }

class Reading {
  final String id;
  final ReadingKind kind;
  final DateTime takenAt;

  /// Blood pressure, mmHg.
  final int? systolic;
  final int? diastolic;

  /// Blood sugar, mg/dL, and when it was taken.
  final double? sugar;
  final SugarTiming? sugarTiming;

  /// Weight, kg.
  final double? weightKg;

  /// "Other": the user's own name for the reading and its value, as typed.
  final String? label;
  final String? value;

  final String note;

  const Reading({
    required this.id,
    required this.kind,
    required this.takenAt,
    this.systolic,
    this.diastolic,
    this.sugar,
    this.sugarTiming,
    this.weightKg,
    this.label,
    this.value,
    this.note = '',
  });

  static const int maxTextLength = 40;
  static const int maxNoteLength = 200;

  /// What is wrong with a reading before saving, or null if it can be
  /// saved. Only catches typing mistakes and missing values.
  static ReadingProblem? check(Reading r) {
    switch (r.kind) {
      case ReadingKind.bloodPressure:
        final s = r.systolic, d = r.diastolic;
        if (s == null || d == null) return ReadingProblem.missing;
        if (s < 50 || s > 300 || d < 20 || d > 200 || d >= s) {
          return ReadingProblem.checkNumber;
        }
      case ReadingKind.bloodSugar:
        final v = r.sugar;
        if (v == null || r.sugarTiming == null) return ReadingProblem.missing;
        if (v < 10 || v > 800) return ReadingProblem.checkNumber;
      case ReadingKind.weight:
        final w = r.weightKg;
        if (w == null) return ReadingProblem.missing;
        if (w < 20 || w > 300) return ReadingProblem.checkNumber;
      case ReadingKind.other:
        if ((r.label ?? '').trim().isEmpty || (r.value ?? '').trim().isEmpty) {
          return ReadingProblem.missing;
        }
        if (r.label!.length > maxTextLength ||
            r.value!.length > maxTextLength) {
          return ReadingProblem.tooLong;
        }
    }
    if (r.note.length > maxNoteLength) return ReadingProblem.tooLong;
    return null;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'takenAt': takenAt.toIso8601String(),
    if (systolic != null) 'systolic': systolic,
    if (diastolic != null) 'diastolic': diastolic,
    if (sugar != null) 'sugar': sugar,
    if (sugarTiming != null) 'sugarTiming': sugarTiming!.name,
    if (weightKg != null) 'weightKg': weightKg,
    if (label != null) 'label': label,
    if (value != null) 'value': value,
    if (note.isNotEmpty) 'note': note,
  };

  /// Null if the saved item cannot be read.
  static Reading? fromJson(Map<String, dynamic> j) {
    try {
      final kind = ReadingKind.values.firstWhere((k) => k.name == j['kind']);
      final timing = j['sugarTiming'] == null
          ? null
          : SugarTiming.values.firstWhere((s) => s.name == j['sugarTiming']);
      final r = Reading(
        id: j['id'] as String,
        kind: kind,
        takenAt: DateTime.parse(j['takenAt'] as String),
        systolic: (j['systolic'] as num?)?.toInt(),
        diastolic: (j['diastolic'] as num?)?.toInt(),
        sugar: (j['sugar'] as num?)?.toDouble(),
        sugarTiming: timing,
        weightKg: (j['weightKg'] as num?)?.toDouble(),
        label: j['label'] as String?,
        value: j['value'] as String?,
        note: (j['note'] as String?) ?? '',
      );
      return check(r) == null ? r : null;
    } catch (_) {
      return null;
    }
  }
}

enum ReadingProblem { missing, checkNumber, tooLong }

class ReadingLoadResult {
  final List<Reading> entries;
  final bool hadProblem;
  const ReadingLoadResult(this.entries, this.hadProblem);
}

class ReadingStore {
  static const String _key = 'readings_v1';

  /// Most recent first.
  static Future<ReadingLoadResult> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const ReadingLoadResult([], false);
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const ReadingLoadResult([], true);
      final out = <Reading>[];
      var problem = false;
      for (final item in decoded) {
        final r = item is Map<String, dynamic> ? Reading.fromJson(item) : null;
        if (r == null) {
          problem = true;
        } else {
          out.add(r);
        }
      }
      out.sort((a, b) => b.takenAt.compareTo(a.takenAt));
      return ReadingLoadResult(out, problem);
    } catch (_) {
      return const ReadingLoadResult([], true);
    }
  }

  static Future<void> save(List<Reading> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

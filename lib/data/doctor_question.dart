// Questions the user wants to ask their doctor, nurse or ASHA worker.
// The app only stores what the user writes. It never answers questions.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class DoctorQuestion {
  final String id;
  final String text;
  final bool asked;
  final DateTime createdAt;

  static const int maxLength = 300;

  const DoctorQuestion({
    required this.id,
    required this.text,
    this.asked = false,
    required this.createdAt,
  });

  /// Trims extra spaces and limits length. Keeps line breaks.
  static String clean(String raw) {
    final cleaned = raw.trim();
    if (cleaned.length <= maxLength) return cleaned;
    return cleaned.substring(0, maxLength).trim();
  }

  bool get isValid => id.trim().isNotEmpty && text.trim().isNotEmpty;

  DoctorQuestion copyWith({bool? asked}) => DoctorQuestion(
    id: id,
    text: text,
    asked: asked ?? this.asked,
    createdAt: createdAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'asked': asked,
    'createdAt': createdAt.toIso8601String(),
  };

  factory DoctorQuestion.fromJson(Map<String, dynamic> json) {
    final created = json['createdAt'] as String?;
    return DoctorQuestion(
      id: (json['id'] as String?) ?? '',
      text: (json['text'] as String?) ?? '',
      asked: (json['asked'] as bool?) ?? false,
      createdAt:
          (created == null ? null : DateTime.tryParse(created)) ??
          DateTime.now(),
    );
  }
}

/// If hadProblem is true, some saved questions could not be read.
/// The screen must tell the user, and must not silently overwrite them.
class DoctorQuestionLoadResult {
  final List<DoctorQuestion> entries;
  final bool hadProblem;
  const DoctorQuestionLoadResult(this.entries, this.hadProblem);
}

class DoctorQuestionStore {
  static const String _key = 'doctor_questions_v1';

  static Future<DoctorQuestionLoadResult> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const DoctorQuestionLoadResult([], false);
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const DoctorQuestionLoadResult([], true);
      final entries = <DoctorQuestion>[];
      var problem = false;
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final q = DoctorQuestion.fromJson(item);
          if (q.isValid) {
            entries.add(q);
          } else {
            problem = true;
          }
        } else {
          problem = true;
        }
      }
      return DoctorQuestionLoadResult(entries, problem);
    } catch (_) {
      return const DoctorQuestionLoadResult([], true);
    }
  }

  static Future<void> save(List<DoctorQuestion> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }
}

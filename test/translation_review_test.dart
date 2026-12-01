import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/app_language.dart';
import 'package:garbhmitra/data/translation_review.g.dart';

/// Reads a CSV file (quotes, commas and line breaks inside quotes allowed).
List<List<String>> _csv(String path) {
  var text = File(path).readAsStringSync();
  if (text.startsWith('﻿')) text = text.substring(1);
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.write(c);
      }
    } else if (c == '"') {
      quoted = true;
    } else if (c == ',') {
      row.add(cell.toString());
      cell.clear();
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(cell.toString());
      cell.clear();
      if (row.any((x) => x.isNotEmpty)) rows.add(row);
      row = <String>[];
    } else {
      cell.write(c);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) {
    row.add(cell.toString());
    rows.add(row);
  }
  return rows;
}

final _signedOff = RegExp(r'^(NATIVE|MEDICAL)_REVIEWED: .*\S.*, .*\d.*$');

bool _reviewed(String status, bool medical) {
  if (!_signedOff.hasMatch(status)) return false;
  return medical ? status.startsWith('MEDICAL_REVIEWED') : true;
}

void main() {
  const dir = 'docs/translations';
  final tracker = _csv('$dir/review_tracker.csv');
  final header = tracker.first;
  final rows = tracker.skip(1).toList();
  int col(String name) => header.indexOf(name);

  test('the tracker covers every screen line and content item', () {
    final en = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    final screenLines = en.keys.where((k) => !k.startsWith('@')).length;
    final content = (jsonDecode(
      File('$dir/content_english.json').readAsStringSync(),
    ) as List).length;
    expect(
      rows.length,
      screenLines + content,
      reason:
          'Out of date. Run: python tool/translation_sheet.py export, '
          'content-export, then tracker',
    );
  });

  test('only the agreed categories and statuses are used', () {
    const categories = {'SHORT_UI_LABEL', 'GENERAL_TEXT', 'MEDICAL'};
    const pending = {
      'PENDING_NATIVE_REVIEW',
      'PENDING_MEDICAL_REVIEW',
      'NOT_TRANSLATED',
    };
    for (final r in rows) {
      expect(categories, contains(r[col('Category')]), reason: r.first);
      for (final lang in ['Telugu', 'Hindi']) {
        final status = r[col('$lang status')];
        expect(
          pending.contains(status) || _signedOff.hasMatch(status),
          isTrue,
          reason: '${r.first} $lang: "$status"',
        );
        final origin = r[col('$lang origin')];
        if (r[col(lang)].isNotEmpty) {
          expect(
            {'AI_TRANSLATED', 'HUMAN_TRANSLATED'},
            contains(origin),
            reason: '${r.first} $lang',
          );
        }
      }
    }
  });

  test('medical rows wait for MEDICAL review, everyday for NATIVE', () {
    for (final r in rows) {
      final medical = r[col('Category')] == 'MEDICAL';
      expect(
        r[col('English status')],
        medical ? 'PENDING_MEDICAL_REVIEW' : 'SOURCE',
        reason: r.first,
      );
      for (final lang in ['Telugu', 'Hindi']) {
        final status = r[col('$lang status')];
        if (_signedOff.hasMatch(status)) continue;
        expect(
          status,
          medical ? 'PENDING_MEDICAL_REVIEW' : 'PENDING_NATIVE_REVIEW',
          reason: '${r.first} $lang',
        );
      }
    }
  });

  test('nothing is marked approved without a person and a date', () {
    for (final f in Directory(dir).listSync().whereType<File>()) {
      if (!f.path.endsWith('.csv')) continue;
      final text = f.readAsStringSync();
      expect(text, isNot(contains('APPROVED')), reason: f.path);
    }
    // A NATIVE sign-off never counts as a medical review.
    expect(_reviewed('NATIVE_REVIEWED: R. K., 2026-12-01', true), isFalse);
    expect(_reviewed('MEDICAL_REVIEWED: Dr S., 2026-12-01', true), isTrue);
    expect(_reviewed('MEDICAL_REVIEWED', true), isFalse);
  });

  test('the app uses the same counts as the sheets', () {
    for (final (code, lang) in [('te', 'Telugu'), ('hi', 'Hindi')]) {
      final medical = rows
          .where((r) => r[col('Category')] == 'MEDICAL')
          .where((r) => !_reviewed(r[col('$lang status')], true))
          .length;
      final native = rows
          .where((r) => r[col('Category')] != 'MEDICAL')
          .where((r) => !_reviewed(r[col('$lang status')], false))
          .length;
      expect(
        medicalReviewPendingCount[code],
        medical,
        reason: 'Run: python tool/translation_sheet.py tracker',
      );
      expect(nativeReviewPendingCount[code], native);
      // While anything is pending, health screens say so.
      expect(AppLanguages.medicalPending(code), medical > 0);
    }
    expect(AppLanguages.medicalPending('en'), isFalse);
  });

  test('every screen with medical wording shows the review note', () {
    final tool = File('tool/translation_sheet.py').readAsStringSync();
    final start = tool.indexOf('MEDICAL_KEYS = {');
    final block = tool.substring(start, tool.indexOf('}', start));
    final keys = RegExp(r'"(\w+)"')
        .allMatches(block)
        .map((m) => m.group(1)!)
        .toList();
    expect(keys.length, greaterThan(40));
    // Not marked on purpose: the home screen already says its content is
    // "not medical advice", and the lock screen only offers emergency help.
    const exempt = {'home_screen.dart', 'app_lock_screen.dart'};
    for (final f in Directory('lib/screens').listSync().whereType<File>()) {
      final name = f.uri.pathSegments.last;
      if (exempt.contains(name)) continue;
      final src = f.readAsStringSync();
      final used = keys.where((k) => RegExp('\\.$k\\b').hasMatch(src));
      if (used.isEmpty) continue;
      expect(
        src,
        contains('MedicalReviewNotice'),
        reason: '$name uses $used without the review note',
      );
    }
  });

  test('the 303 short labels Claude checked are noted as an AI check', () {
    final noted = rows
        .where((r) => r[col('Notes')].contains('AI check, not a human'))
        .length;
    expect(noted, 303);
  });
}

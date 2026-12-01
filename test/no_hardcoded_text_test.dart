import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Screen text must come from lib/l10n/app_en.arb so it can be translated.
/// This test fails if a screen shows English typed directly in the code,
/// for example Text('Hello') or labelText: 'Name'.
///
/// Strings that only join translated values (like '$a · $b') are allowed.
void main() {
  test('screens do not contain hard-coded English text', () {
    final files = [
      File('lib/main.dart'),
      ...Directory('lib/screens')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart')),
    ];
    final pattern = RegExp(
      r"""(?:Text\(|labelText:\s*|helperText:\s*|tooltip:\s*|_toast\()\s*'((?:[^'\\]|\\.)*)'""",
    );
    final problems = <String>[];

    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        for (final m in pattern.allMatches(lines[i])) {
          final literal = m
              .group(1)!
              .replaceAll(RegExp(r'\$\{[^}]*\}'), '')
              .replaceAll(RegExp(r'\$[A-Za-z_][A-Za-z0-9_]*'), '');
          if (RegExp('[A-Za-z]').hasMatch(literal)) {
            problems.add('${file.path}:${i + 1}: ${lines[i].trim()}');
          }
        }
      }
    }

    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}

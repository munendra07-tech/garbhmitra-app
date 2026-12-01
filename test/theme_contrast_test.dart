import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/theme/app_theme.dart';

/// WCAG contrast ratio between two colours (1 to 21).
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  // Normal text must reach 4.5:1 (WCAG AA) so it stays readable for
  // everyone, including on cheap screens in bright light.
  const textPairs = {
    'ink on ivory': (AppColors.ink, AppColors.ivory),
    'ink on white': (AppColors.ink, AppColors.white),
    'soft ink on ivory': (AppColors.inkSoft, AppColors.ivory),
    'soft ink on white': (AppColors.inkSoft, AppColors.white),
    'deep sage on ivory': (AppColors.sageDeep, AppColors.ivory),
    'white on deep sage': (AppColors.white, AppColors.sageDeep),
    'ink on sage soft': (AppColors.ink, AppColors.sageSoft),
    'deep sage on sage soft': (AppColors.sageDeep, AppColors.sageSoft),
    'ink on notice': (AppColors.ink, AppColors.noticeBg),
    'ink on draft': (AppColors.ink, AppColors.draftBg),
    'ink on calm': (AppColors.ink, AppColors.calmBg),
    'deep peach on peach soft': (AppColors.peachDeep, AppColors.peachSoft),
    'deep lavender on lavender soft': (
      AppColors.lavenderDeep,
      AppColors.lavenderSoft,
    ),
    'danger on danger soft': (AppColors.danger, AppColors.dangerSoft),
    'danger on white': (AppColors.danger, AppColors.white),
  };

  for (final e in textPairs.entries) {
    test('readable text: ${e.key}', () {
      final (fg, bg) = e.value;
      expect(contrast(fg, bg), greaterThanOrEqualTo(4.5));
    });
  }

  test('field and button outlines are visible (3:1)', () {
    expect(
      contrast(AppColors.outline, AppColors.white),
      greaterThanOrEqualTo(3),
    );
    expect(
      contrast(AppColors.outline, AppColors.ivory),
      greaterThanOrEqualTo(3),
    );
  });

  test('the app uses the Gentle Garden theme', () {
    final t = AppTheme.light();
    expect(t.scaffoldBackgroundColor, AppColors.ivory);
    expect(t.colorScheme.primary, AppColors.sageDeep);
    expect(t.colorScheme.error, AppColors.danger);
  });
}

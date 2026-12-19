import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/models/historical_event.dart';
import 'package:solar_system_flutter/theme/app_theme.dart';
import 'package:solar_system_flutter/theme/arabic_font.dart';
import 'package:solar_system_flutter/widgets/timeline_panel.dart';

double contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  test('English falls back to Roboto before the Arabic font, which has Latin letters too', () {
    expect(buildAppTheme().textTheme.bodyMedium!.fontFamilyFallback, ['Roboto', arabicFont]);
  });

  // 4.5 is what WCAG asks for normal text.
  test('texts can be read on every surface', () {
    const texts = [AppColors.text, AppColors.bodyText, AppColors.mutedText, AppColors.errorText, AppColors.accent];
    const surfaces = [AppColors.background, AppColors.surface, AppColors.raisedSurface];
    for (final text in texts) {
      for (final surface in surfaces) {
        expect(contrast(text, surface), greaterThanOrEqualTo(4.5), reason: '$text on $surface');
      }
    }
  });

  test('white text can be read on every fill', () {
    for (final fill in const [AppColors.primary, AppColors.correct, AppColors.wrong]) {
      expect(contrast(AppColors.text, fill), greaterThanOrEqualTo(4.5), reason: '$fill');
    }
  });

  test('the type of an event can be read on its badge', () {
    for (final type in HistoricalEventType.values) {
      final badge = Color.alphaBlend(eventTypeBadgeColor(type), AppColors.surface);
      expect(contrast(eventTypeColor(type), badge), greaterThanOrEqualTo(4.5), reason: type.name);
    }
  });
}

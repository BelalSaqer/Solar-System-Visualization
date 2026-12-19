import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/data/planets_data.dart';
import 'package:solar_system_flutter/l10n/l10n.dart';
import 'package:solar_system_flutter/models/app_message.dart';
import 'package:solar_system_flutter/models/historical_event.dart';
import 'package:solar_system_flutter/utils/number_format.dart';
import 'package:solar_system_flutter/widgets/info_sheet.dart';
import 'package:solar_system_flutter/widgets/planet_info_panel.dart';

import '../support/app.dart';
import '../support/texts.dart';

final _arabicLetter = RegExp('[\u0621-\u064A]');

Map<String, Object?> _arb(String language) =>
    jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync()) as Map<String, Object?>;

Iterable<String> _keys(Map<String, Object?> arb) => arb.keys.where((key) => !key.startsWith('@'));

/// [text] without the marks that keep a value's own direction in a sentence.
String _unmarked(String text) => text.replaceAll(RegExp('[\u2066\u2068\u2069]'), '');

void main() {
  group('the two language files', () {
    final english = _arb('en');
    final arabic = _arb('ar');

    test('have the same texts', () {
      expect(_keys(arabic).toSet(), _keys(english).toSet());
    });

    test('mention the same values', () {
      for (final key in _keys(english)) {
        final declared = (english['@$key'] as Map<String, Object?>?)?['placeholders'] as Map<String, Object?>?;
        for (final value in declared?.keys ?? const <String>[]) {
          expect(arabic[key], matches(RegExp('\\{$value[,}]')), reason: key);
        }
      }
    });

    test('are in Arabic, with the digits 0-9 and tanween before the alif', () {
      for (final key in _keys(arabic)) {
        final text = arabic[key]! as String;
        if (key != 'eventWithYear' && key != 'degreesCelsius') expect(text, matches(_arabicLetter), reason: key);
        expect(text, isNot(matches(RegExp('[\u0660-\u0669]'))), reason: key);
        expect(text, isNot(contains('\u0627\u064B')), reason: key);
      }
    });

    test('leave no mark open', () {
      for (final key in _keys(arabic)) {
        final text = arabic[key]! as String;
        expect(RegExp('[\u2066\u2068]').allMatches(text).length, RegExp('\u2069').allMatches(text).length, reason: key);
      }
    });
  });

  test('the Arabic year of every planet has the right form of "day"', () {
    expect(
      [for (final planet in planets) ar.earthDays(planet.orbitalPeriod, formatNumber(planet.orbitalPeriod))],
      [
        '88 يومًا أرضيًا',
        '225 يومًا أرضيًا',
        // The standard rule for fractions.
        '365.25 يوم أرضي',
        '687 يومًا أرضيًا',
        '4,333 يومًا أرضيًا',
        '10,756 يومًا أرضيًا',
        '30,687 يومًا أرضيًا',
        '60,190 يومًا أرضيًا',
        '90,553 يومًا أرضيًا',
      ],
    );
    expect(
      [
        for (final days in [1, 2, 3, 100]) ar.earthDays(days, '$days'),
      ],
      ['يوم أرضي واحد', 'يومان أرضيان', '3 أيام أرضية', '100 يوم أرضي'],
    );
  });

  test('every message, tab and kind of event has a text in both languages', () {
    for (final code in MessageCode.values) {
      final message = AppMessage(code, value: '404');
      expect(en.messageText(message), isNotEmpty);
      if (code != MessageCode.fromWorker) expect(ar.messageText(message), matches(_arabicLetter), reason: code.name);
    }
    for (final panel in InfoPanel.values) {
      expect(panel.label(ar), matches(_arabicLetter));
    }
    for (final type in HistoricalEventType.values) {
      expect(ar.eventTypeName(type), matches(_arabicLetter));
    }
  });

  testWidgets('dates are written out, with the digits 0-9', (tester) async {
    // Loads the names of the months, as the app does.
    await tester.pumpWidget(inApp(const SizedBox()));
    expect(en.longDate(DateTime(2026, 12, 11)), '11 December 2026');
    await tester.pumpWidget(inApp(const SizedBox(), locale: const Locale('ar')));
    expect(ar.longDate(DateTime(2026, 12, 11)), '11 ديسمبر 2026');
  });

  testWidgets('a planet is described in Arabic, with the same numbers', (tester) async {
    useScreen(tester, const Size(390, 1200));
    Future<List<String>> show(String planet) async {
      await tester.pumpWidget(
        inApp(PlanetInfoPanel(planet: planets.firstWhere((p) => p.name == planet)), locale: const Locale('ar')),
      );
      return [for (final text in tester.widgetList<Text>(find.byType(Text))) _unmarked(text.data ?? '')];
    }

    expect(
      await show('Mars'),
      containsAll(['المريخ', '228 مليون كم', '687 يومًا أرضيًا', 'حرارة السطح', '-65°C', '6,779 كم']),
    );
    expect(await show('Saturn'), containsAll(['زحل', '1.4 مليار كم', 'متوسط الحرارة', '-140°C', '116,464 كم']));
  });
}

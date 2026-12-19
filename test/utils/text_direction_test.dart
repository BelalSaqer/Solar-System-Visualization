import 'dart:ui' show TextDirection;

import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/utils/text_direction.dart';

void main() {
  test('the first letter decides', () {
    expect(directionOf('Mars'), TextDirection.ltr);
    expect(directionOf('المريخ (Mars)'), TextDirection.rtl);
    expect(directionOf('Mars: المريخ'), TextDirection.ltr);
    expect(directionOf('1. «زحل»'), TextDirection.rtl);
    expect(directionOf('火星'), TextDirection.ltr);
  });

  test('digits and signs alone decide nothing', () {
    for (final text in ['', '  ', '2026', '15°', '?!']) {
      expect(directionOf(text), isNull, reason: text);
    }
  });

  test('Latin names and units are kept in order inside Arabic', () {
    // What is kept together is shown in brackets here.
    String marked(String text) => isolateLatin(text).replaceAll('\u2066', '[').replaceAll('\u2069', ']');
    for (final (text, expected) in const [
      ('المجرة NGC 1316 في الفرن', 'المجرة [NGC 1316] في الفرن'),
      ('المذنب (3I/ATLAS)، و67P/Churyumov–Gerasimenko.', 'المذنب ([3I/ATLAS])، و[67P/Churyumov–Gerasimenko].'),
      ('بسرعة 40.5 km/s عند -65 °C', 'بسرعة [40.5 km/s] عند [-65 °C]'),
      ('على بعد 1.5 AU و2,500 nm', 'على بعد [1.5 AU] و[2,500 nm]'),
      ("تصوير J. R. Smith وJosé O'Neil", "تصوير [J. R. Smith] و[José O'Neil]"),
      ('رصد Swift. وفي 2025 رصد M31، M32', 'رصد [Swift]. وفي 2025 رصد [M31]، [M32]'),
      ('في عام 2025 Hubble', 'في عام 2025 [Hubble]'),
      ('354 يومًا، من 2 فبراير 2025', '354 يومًا، من 2 فبراير 2025'),
    ]) {
      expect(marked(text), expected);
    }
  });
}

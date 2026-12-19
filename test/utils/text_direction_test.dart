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
}

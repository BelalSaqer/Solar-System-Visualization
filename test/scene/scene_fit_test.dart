import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/data/planets_data.dart';
import 'package:solar_system_flutter/scene/display_scale.dart';
import 'package:solar_system_flutter/scene/scene_fit.dart';

void main() {
  test('planets keep their order in distance and size', () {
    for (var i = 1; i < planets.length; i++) {
      expect(
        displayOrbitRadius(planets[i].distanceFromSun),
        greaterThan(displayOrbitRadius(planets[i - 1].distanceFromSun)),
      );
    }
    final bySize = [...planets]..sort((a, b) => a.size.compareTo(b.size));
    final byDrawnSize = [...planets]..sort((a, b) => displayBodyRadius(a.size).compareTo(displayBodyRadius(b.size)));
    expect(byDrawnSize, bySize);
  });

  const areas = {
    'a phone': Rect.fromLTRB(0, 80, 390, 780),
    'a phone held sideways': Rect.fromLTRB(0, 0, 844, 334),
    'a desktop window': Rect.fromLTRB(0, 80, 1060, 836),
    'a very narrow window': Rect.fromLTRB(0, 0, 60, 900),
  };
  for (final MapEntry(key: name, value: area) in areas.entries) {
    group('on $name', () {
      final fit = SceneFit(area, planets);

      test('the whole system is visible and fills the width or the height', () {
        final width = 2 * fit.systemRadius * fit.scale;
        final height = width * fit.tilt;
        expect(width, lessThanOrEqualTo(area.width));
        expect(height, lessThanOrEqualTo(area.height));
        expect(math.max(width / area.width, height / area.height), greaterThan(0.59));
      });

      test('Mercury never goes through the Sun', () {
        final nearest = displayOrbitRadius(planets.first.distanceFromSun) * fit.tilt;
        expect(nearest - displayBodyRadius(planets.first.size), greaterThan(fit.sunRadius));
        expect(fit.sunRadius, greaterThan(displayBodyRadius(1)));
      });
    });
  }

  test('a view without a size does no harm', () {
    final fit = SceneFit(Rect.zero, planets);
    expect(fit.scale, greaterThan(0));
    expect(fit.focusZoom(planets.first).isFinite, isTrue);
  });
}

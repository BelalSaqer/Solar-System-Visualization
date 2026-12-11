import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/data/planets_data.dart';
import 'package:solar_system_flutter/scene/display_scale.dart';
import 'package:solar_system_flutter/scene/projection.dart';
import 'package:solar_system_flutter/scene/ring_mesh.dart';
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

      test('every planet, rings included, stays inside the view all the way round', () {
        if (area.width < 100) return; // Too narrow for any planet; only the orbits must fit.
        final projection = SceneProjection(center: fit.center, scale: fit.scale, rotation: 0, tilt: fit.tilt);
        for (final planet in planets) {
          final orbit = displayOrbitRadius(planet.distanceFromSun);
          final rings = planet.ringTexture == null ? 1 : ringOuterRadius;
          final reach = displayBodyRadius(planet.size) * rings * fit.scale;
          for (var degrees = 0; degrees < 360; degrees += 5) {
            final angle = degrees * math.pi / 180;
            final centre = projection.toScreen(Offset(math.cos(angle), math.sin(angle)) * orbit);
            final disc = Rect.fromCircle(center: centre, radius: reach);
            expect(
              area.inflate(0.5).contains(disc.topLeft) && area.inflate(0.5).contains(disc.bottomRight),
              isTrue,
              reason: '${planet.name} at $degrees°: $disc',
            );
          }
        }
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

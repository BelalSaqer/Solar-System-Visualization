import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/data/planets_data.dart';
import 'package:solar_system_flutter/scene/asteroid_belt.dart';
import 'package:solar_system_flutter/scene/display_scale.dart';
import 'package:solar_system_flutter/scene/hit_testing.dart';
import 'package:solar_system_flutter/scene/missions.dart';
import 'package:solar_system_flutter/scene/orbits.dart';
import 'package:solar_system_flutter/scene/solar_scene.dart';

void main() {
  final earth = planets[2];
  final mars = planets[3];
  final jupiter = planets[4];
  final pluto = planets[8];

  group('orbits', () {
    test('start at their fixed angles, the same on every platform', () {
      // Version 1 used String.hashCode, which differs between web and native.
      expect(orbitAngleFor(earth, 0), closeTo(285 * math.pi / 180, 1e-9));
      expect({for (final planet in planets) planet.startAngleDegrees}, hasLength(planets.length));
    });

    test('are faster near the Sun', () {
      for (var i = 1; i < planets.length; i++) {
        expect(planets[i].orbitSpeed, lessThan(planets[i - 1].orbitSpeed));
      }
    });

    test('the Moon stays outside Earth', () {
      for (var time = 0.0; time < 40; time += 1.7) {
        expect(moonPosition(earth, 0, time).distance, greaterThan(displayBodyRadius(earth.size) * 1.3));
      }
    });
  });

  group('the asteroid belt', () {
    final belt = createAsteroidBelt(sprites: 4);

    test('lies between Mars and Jupiter', () {
      for (final asteroid in belt) {
        final distance = asteroid.position(12).distance;
        expect(distance, greaterThan(displayOrbitRadius(mars.distanceFromSun) + displayBodyRadius(mars.size)));
        expect(distance, lessThan(displayOrbitRadius(jupiter.distanceFromSun) - displayBodyRadius(jupiter.size) + 1));
      }
    });

    test('moves, slower than Mars and faster than Jupiter', () {
      for (final asteroid in belt) {
        expect(asteroid.orbitSpeed, inExclusiveRange(jupiter.orbitSpeed, mars.orbitSpeed));
      }
    });

    test('is the same at every visit', () {
      expect(
        createAsteroidBelt(sprites: 4).map((asteroid) => asteroid.position(3)),
        belt.map((asteroid) => asteroid.position(3)),
      );
    });
  });

  group('missions', () {
    test('start at the orbit of Earth', () {
      for (final mission in spaceMissions) {
        expect(
          mission.position(0, planets, 5).distance,
          closeTo(displayOrbitRadius(earth.distanceFromSun), 1e-9),
          reason: mission.name,
        );
      }
    });

    test('New Horizons arrives where Pluto is', () {
      final newHorizons = spaceMissions.firstWhere((mission) => mission.destination == 'Pluto');
      for (final time in [0.0, 50.0, 4000.0]) {
        expect((newHorizons.position(1, planets, time) - planetPosition(pluto, time)).distance, lessThan(1e-6));
      }
    });

    test('Voyager 1 leaves the system', () {
      final voyager = spaceMissions.firstWhere((mission) => mission.destination == null);
      expect(voyager.position(1, planets, 0).distance, greaterThan(displayOrbitRadius(pluto.distanceFromSun)));
    });
  });

  group('the scene', () {
    SolarScene scene() => SolarScene(planets, const Rect.fromLTRB(0, 0, 1000, 700));

    test('draws the planets behind the Sun first and those in front of it last', () {
      final s = scene();
      for (var i = 0; i < 20; i++) {
        s.advance(7, orbiting: true);
        final bodies = s.bodiesByDepth();
        final sun = bodies.indexWhere((body) => body.planet == null);
        for (final (index, body) in bodies.indexed) {
          if (index < sun) expect(body.center.dy, lessThanOrEqualTo(bodies[sun].center.dy + 1e-6));
          if (index > sun) expect(body.center.dy, greaterThanOrEqualTo(bodies[sun].center.dy - 1e-6));
        }
      }
    });

    test('finds the planet under a finger, also the small ones', () {
      final s = scene();
      for (final body in s.bodiesByDepth()) {
        if (body.planet case final planet?) {
          expect(s.planetAt(body.center), planet);
          expect(s.planetAt(body.center + const Offset(0, 8)), planet);
        }
      }
      expect(s.planetAt(const Offset(5, 5)), isNull);
    });

    test('stands still when paused, but the camera can still move', () {
      final s = scene()..advance(3, orbiting: true);
      s
        ..show('Mars')
        ..advance(0.5, orbiting: false);
      expect(s.simTime, 3);
      expect(s.camera.zoom, greaterThan(1));
    });

    test('an unknown name shows the whole system', () {
      final s = scene()..show('Vulcan');
      expect(s.camera.followed, isNull);
    });
  });

  test('the nearest of two overlapping targets is hit', () {
    final targets = [
      (center: Offset.zero, radius: 5.0, value: 'a'),
      (center: const Offset(20, 0), radius: 5.0, value: 'b'),
    ];
    expect(nearestTarget(const Offset(8, 0), targets), 'a');
    expect(nearestTarget(const Offset(12, 0), targets), 'b');
    expect(nearestTarget(const Offset(60, 0), targets), isNull);
  });
}

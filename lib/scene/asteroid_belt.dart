import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'display_scale.dart';

/// One body in the belt between Mars and Jupiter.
class Asteroid {
  static const double minDistance = 24.5;
  static const double maxDistance = 27.5;

  final double startAngle;

  /// Distance from the Sun, in the same units as `Planet.distanceFromSun`.
  final double distance;

  /// Radius in display units.
  final double radius;

  /// Which of the prepared pictures it uses.
  final int sprite;

  const Asteroid({required this.startAngle, required this.distance, required this.radius, required this.sprite});

  /// Radians per second. Kepler's third law, set so that the belt is slower
  /// than Mars and faster than Jupiter: the inner bodies overtake the outer ones.
  double get orbitSpeed => 0.0075 * math.pow(22 / distance, 1.5);

  Offset position(double simTime) =>
      Offset.fromDirection(startAngle + simTime * orbitSpeed, displayOrbitRadius(distance));
}

/// Always the same belt, because the random numbers have a fixed seed.
List<Asteroid> createAsteroidBelt({int count = 240, required int sprites}) {
  final random = math.Random(11);
  return [
    for (var i = 0; i < count; i++)
      Asteroid(
        startAngle: (i + random.nextDouble()) / count * 2 * math.pi,
        distance: Asteroid.minDistance + random.nextDouble() * (Asteroid.maxDistance - Asteroid.minDistance),
        radius: 0.12 + random.nextDouble() * 0.2,
        sprite: random.nextInt(sprites),
      ),
  ];
}

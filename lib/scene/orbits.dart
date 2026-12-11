import 'dart:math' as math;
import 'dart:ui' show Offset;

import '../models/planet.dart';
import 'display_scale.dart';

/// Angle of [planet] on its orbit, in radians, after [simTime] seconds.
double orbitAngleFor(Planet planet, double simTime) =>
    planet.startAngleDegrees * math.pi / 180 + simTime * planet.orbitSpeed;

Planet? findPlanetByName(String? name, List<Planet> planets) {
  for (final planet in planets) {
    if (planet.name == name) return planet;
  }
  return null;
}

/// Where [planet] is drawn in the plane of the orbits, after [simTime] seconds.
Offset planetPosition(Planet planet, double simTime) =>
    Offset.fromDirection(orbitAngleFor(planet, simTime), displayOrbitRadius(planet.distanceFromSun));

/// Angle of a moon on its orbit around [planet].
double moonAngle(Planet planet, int moonIndex, double simTime) =>
    simTime * (planet.orbitSpeed * 5 + 0.2) + 2 * math.pi * moonIndex / planet.moons.length;

/// Where a moon is, seen from the middle of [planet]. It is measured in radii of
/// the planet as drawn, so the moon never ends up inside it.
Offset moonPosition(Planet planet, int moonIndex, double simTime) => Offset.fromDirection(
  moonAngle(planet, moonIndex, simTime),
  planet.moons[moonIndex].distance / planet.size * displayBodyRadius(planet.size),
);

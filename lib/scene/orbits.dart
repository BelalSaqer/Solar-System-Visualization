import 'dart:math' as math;
import 'dart:ui' show Offset;

import '../models/planet.dart';

/// Angle of [planet] on its orbit, in radians, after [simTime] seconds.
double orbitAngleFor(Planet planet, double simTime) =>
    planet.startAngleDegrees * math.pi / 180 + simTime * planet.orbitSpeed;

Planet? findPlanetByName(String? name, List<Planet> planets) {
  for (final planet in planets) {
    if (planet.name == name) return planet;
  }
  return null;
}

/// World position of [planet], rotated with the camera by [viewRotation]. The Sun is the origin.
Offset planetWorldPosition(Planet planet, double simTime, double viewRotation) =>
    Offset.fromDirection(orbitAngleFor(planet, simTime) + viewRotation, planet.distanceFromSun);

/// World position of one of [planet]'s moons, in the same frame as [planetWorldPosition].
Offset moonWorldPosition(Planet planet, int moonIndex, double simTime, double viewRotation) {
  final moon = planet.moons[moonIndex];
  final angle = simTime * (planet.orbitSpeed * 5 + 0.2) + 2 * math.pi * moonIndex / planet.moons.length;
  return planetWorldPosition(planet, simTime, viewRotation) + Offset.fromDirection(angle + viewRotation, moon.distance);
}

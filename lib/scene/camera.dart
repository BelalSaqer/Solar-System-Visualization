import 'dart:ui' show Offset;

import '../models/planet.dart';
import 'orbits.dart';

const double kMaxWorldRadius = 94;
const double kZoomTargetMin = 0.7;
const double kZoomTargetMax = 4.5;

/// Camera zoom to use when focusing [planetName], or 1.0 (full overview)
/// when null or unknown. Closer planets get a tighter zoom so they read
/// clearly; farther planets zoom just enough to include their orbit.
double computeZoomTarget(String? planetName, List<Planet> allPlanets) {
  final planet = findPlanetByName(planetName, allPlanets);
  if (planet == null) return 1;
  return (kMaxWorldRadius / (planet.distanceFromSun + 10)).clamp(kZoomTargetMin, kZoomTargetMax);
}

/// World-space point (already rotated by [viewRotation]) that the camera
/// should center on to keep [planetName] in view, or [Offset.zero] (the
/// Sun) when null or unknown.
Offset computePanTarget(String? planetName, List<Planet> allPlanets, double simTime, double viewRotation) {
  final planet = findPlanetByName(planetName, allPlanets);
  return planet == null ? Offset.zero : planetWorldPosition(planet, simTime, viewRotation);
}

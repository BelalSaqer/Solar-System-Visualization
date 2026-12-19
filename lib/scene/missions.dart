import 'dart:math' as math;
import 'dart:ui' show Color, Offset;

import '../models/planet.dart';
import 'display_scale.dart';
import 'orbits.dart';

/// A spacecraft and the curve it flies from Earth's orbit outwards. The curve is
/// a drawing aid, not the real trajectory.
class SpaceMission {
  /// The English name. `AppContent` has the name to show.
  final String name;
  final Color color;

  /// Where the curve leaves Earth's orbit, in degrees.
  final double launchAngleDegrees;

  /// How far the curve turns around the Sun when there is no [destination].
  final double sweepDegrees;

  /// The planet where the curve ends, or null for a flight out of the system.
  final String? destination;

  const SpaceMission({
    required this.name,
    required this.color,
    required this.launchAngleDegrees,
    this.sweepDegrees = 0,
    this.destination,
  });

  /// Where the craft is when it has done [progress] (0 to 1) of its way.
  Offset position(double progress, List<Planet> planets, double simTime) {
    final target = findPlanetByName(destination, planets);
    final launchAngle = launchAngleDegrees * math.pi / 180;
    final sweep = target == null
        ? sweepDegrees * math.pi / 180
        // The short way round to where the planet is now.
        : _shortestTurn(orbitAngleFor(target, simTime) - launchAngle);

    final start = displayOrbitRadius(_earthDistance);
    final end = displayOrbitRadius(target?.distanceFromSun ?? _edgeDistance);
    // Most of the turn happens near the Sun, then the curve straightens.
    final turn = 1 - (1 - progress) * (1 - progress);
    return Offset.fromDirection(launchAngle + sweep * turn, start + (end - start) * progress);
  }

  static const double _earthDistance = 16;

  /// Just past Pluto's orbit.
  static const double _edgeDistance = 92;

  static double _shortestTurn(double angle) => math.atan2(math.sin(angle), math.cos(angle));
}

const List<SpaceMission> spaceMissions = [
  SpaceMission(name: 'Voyager 1', color: Color(0xFF5BE49B), launchAngleDegrees: 200, sweepDegrees: 70),
  SpaceMission(name: 'New Horizons', color: Color(0xFFFFB74D), launchAngleDegrees: 320, destination: 'Pluto'),
];

/// How far a spacecraft is after [simTime] seconds. It starts again at the end.
double missionProgress(double simTime) => (simTime / 30) % 1;

import 'dart:math' as math;
import 'dart:typed_data';

import 'vec3.dart';

/// Where the ring strip starts and ends, in radii of Saturn. Measured on the
/// picture: the Cassini gap and the Encke gap are at their real distances.
const double ringInnerRadius = 1.15;
const double ringOuterRadius = 2.34;

const int _segments = 64;

/// Half of the rings around a planet of radius 1 as a triangle strip: x and y of
/// an inner and an outer point in turns, y down.
///
/// [north] is the planet's axis in view space. The half with [inFront] is the
/// one between the planet and the viewer.
Float32List ringHalf(Vec3 north, {required bool inFront}) {
  // `across` lies in the ring and in the screen, so the two halves meet there.
  final flat = Vec3(-north.y, north.x, 0);
  final across = flat.length < 1e-6 ? const Vec3(1, 0, 0) : flat.normalized;
  final ahead = across.cross(north);
  final towardsViewer = ahead.z >= 0 ? ahead : ahead * -1;
  final side = inFront ? towardsViewer : towardsViewer * -1;

  final points = Float32List((_segments + 1) * 4);
  for (var i = 0; i <= _segments; i++) {
    final angle = math.pi * i / _segments;
    final direction = across * math.cos(angle) + side * math.sin(angle);
    points[i * 4] = direction.x * ringInnerRadius;
    points[i * 4 + 1] = -direction.y * ringInnerRadius;
    points[i * 4 + 2] = direction.x * ringOuterRadius;
    points[i * 4 + 3] = -direction.y * ringOuterRadius;
  }
  return points;
}

/// The place on the strip picture for each point of [ringHalf]: the left edge
/// for the inner points and the right edge for the outer ones.
Float32List ringMapPoints(double width, double height) {
  final points = Float32List((_segments + 1) * 4);
  for (var i = 0; i <= _segments; i++) {
    points[i * 4 + 1] = height / 2;
    points[i * 4 + 2] = width;
    points[i * 4 + 3] = height / 2;
  }
  return points;
}

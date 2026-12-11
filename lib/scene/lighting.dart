import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'projection.dart';
import 'vec3.dart';

/// Direction from something at [position] to the Sun, in view space.
///
/// The light always comes a little from the viewer's side. Without that, a
/// planet in front of the Sun would be a black disc.
Vec3 lightDirection(Offset position, SceneProjection projection) {
  if (position == Offset.zero) return const Vec3(0, 0, 1);
  final toSun = projection.toView(Vec3(-position.dx, -position.dy, 0)).normalized;
  return Vec3(toSun.x, toSun.y, math.max(toSun.z, 0.35)).normalized;
}

/// Brightness (0 to 1) of a surface. [facing] is the cosine of the angle between
/// the surface and the light: 1 faces the Sun, -1 faces away.
double brightness(double facing) {
  const night = 0.2;
  final day = ((facing + 0.15) / 1.0).clamp(0.0, 1.0);
  return night + (1 - night) * day;
}

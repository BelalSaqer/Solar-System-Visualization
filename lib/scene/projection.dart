import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'vec3.dart';

/// Where things in the solar system appear on the screen.
///
/// World: all orbits lie in the x/y plane, the Sun is the origin, z is up, and
/// planets move counterclockwise seen from above, as the real ones do.
/// View: x is right, y is up, z points at the viewer.
/// Screen: pixels, y is down. There is no perspective.
class SceneProjection {
  /// The screen position of [pan].
  final Offset center;

  /// Pixels per world unit.
  final double scale;

  /// The world point in the middle of the picture.
  final Offset pan;

  /// How much a circle around the Sun is squashed: 1 is seen from straight
  /// above, 0 from the side. This is the sine of the camera's height angle.
  final double tilt;

  final double _cosRotation;
  final double _sinRotation;
  final double _cosHeight;

  SceneProjection({
    required this.center,
    required this.scale,
    required double rotation,
    required this.tilt,
    this.pan = Offset.zero,
  }) : _cosRotation = math.cos(rotation),
       _sinRotation = math.sin(rotation),
       _cosHeight = math.sqrt(math.max(0, 1 - tilt * tilt));

  Offset toScreen(Offset world) {
    final p = world - pan;
    final x = p.dx * _cosRotation - p.dy * _sinRotation;
    final y = p.dx * _sinRotation + p.dy * _cosRotation;
    return Offset(center.dx + x * scale, center.dy - y * tilt * scale);
  }

  /// Bigger is nearer to the viewer.
  double depthOf(Offset world) => toView(Vec3(world.dx, world.dy, 0)).z;

  /// Turns a world direction into a view direction.
  Vec3 toView(Vec3 world) {
    final x = world.x * _cosRotation - world.y * _sinRotation;
    final y = world.x * _sinRotation + world.y * _cosRotation;
    return Vec3(x, y * tilt + world.z * _cosHeight, world.z * tilt - y * _cosHeight);
  }

  /// The step in the plane of the orbits that moves a point by [pixels].
  Offset toWorldStep(Offset pixels) {
    final x = pixels.dx / scale;
    final y = -pixels.dy / (scale * tilt);
    return Offset(x * _cosRotation + y * _sinRotation, y * _cosRotation - x * _sinRotation);
  }
}

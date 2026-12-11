import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/scene/projection.dart';
import 'package:solar_system_flutter/scene/vec3.dart';

void main() {
  SceneProjection projection({double rotation = 0, double tilt = 0.5}) =>
      SceneProjection(center: const Offset(200, 100), scale: 2, rotation: rotation, tilt: tilt);

  test('the Sun is in the middle, and circles are squashed by the tilt', () {
    final p = projection();
    expect(p.toScreen(Offset.zero), const Offset(200, 100));
    expect(p.toScreen(const Offset(10, 0)), const Offset(220, 100));
    expect(p.toScreen(const Offset(0, 10)), const Offset(200, 90));
  });

  test('what is lower on the screen is nearer', () {
    final p = projection(rotation: 1);
    for (var angle = 0.1; angle < 6; angle += 0.7) {
      final here = Offset.fromDirection(angle, 10);
      final there = Offset.fromDirection(angle + 2, 10);
      expect(p.depthOf(here) > p.depthOf(there), p.toScreen(here).dy > p.toScreen(there).dy);
    }
  });

  test('a turn changes directions but not lengths', () {
    const direction = Vec3(0.2, -0.5, 0.7);
    for (final rotation in [0.0, 1.0, math.pi, 5.0]) {
      expect(projection(rotation: rotation).toView(direction).length, closeTo(direction.length, 1e-9));
    }
  });

  test('toWorldStep is the way back from toScreen', () {
    final p = projection(rotation: 0.8, tilt: 0.4);
    const pixels = Offset(31, -17);
    final moved = p.toScreen(p.toWorldStep(pixels)) - p.toScreen(Offset.zero);
    expect(moved.dx, closeTo(pixels.dx, 1e-9));
    expect(moved.dy, closeTo(pixels.dy, 1e-9));
  });
}

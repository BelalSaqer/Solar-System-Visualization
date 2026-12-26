import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/scene/lighting.dart';
import 'package:solar_system_flutter/scene/projection.dart';
import 'package:solar_system_flutter/scene/ring_mesh.dart';
import 'package:solar_system_flutter/scene/sphere_mesh.dart';
import 'package:solar_system_flutter/scene/vec3.dart';

void main() {
  final projection = SceneProjection(center: Offset.zero, scale: 1, rotation: 0.4, tilt: 0.5);

  GlobePose pose({double tilt = 0, double spin = 0}) =>
      GlobePose.of(tiltDegrees: tilt, spin: spin, projection: projection);

  group('light', () {
    test('comes from the Sun, on every side of it', () {
      for (var angle = 0.0; angle < 6.2; angle += 0.5) {
        final position = Offset.fromDirection(angle, 30);
        final toSun = projection.toScreen(Offset.zero) - projection.toScreen(position);
        final light = lightDirection(position, projection);
        // The screen's y points down and the view's y points up.
        expect(light.x * toSun.dx - light.y * toSun.dy, greaterThan(0), reason: 'angle $angle');
        expect(light.length, closeTo(1, 1e-9));
        expect(light.z, greaterThan(0));
      }
    });

    test('is brightest towards the Sun and never quite gone', () {
      expect(brightness(1), 1);
      expect(brightness(0), inExclusiveRange(brightness(-1), brightness(1)));
      expect(brightness(-1), greaterThan(0.1));
    });
  });

  group('a globe', () {
    test('has three axes at right angles', () {
      final p = pose(tilt: 26.7, spin: 1.3);
      for (final (a, b) in [(p.zeroEast, p.ninetyEast), (p.ninetyEast, p.north), (p.north, p.zeroEast)]) {
        expect(a.dot(b), closeTo(0, 1e-9));
        expect(a.length, closeTo(1, 1e-9));
      }
    });

    test('has its north pole on top, and turns from west to east', () {
      expect(pose().north.y, greaterThan(0));
      // A place in front moves to the right, as on Earth seen from space.
      Vec3 onEquator(GlobePose pose, double longitude) =>
          pose.zeroEast * math.cos(longitude) + pose.ninetyEast * math.sin(longitude);
      final longitude = List.generate(
        360,
        (i) => i * math.pi / 180,
      ).reduce((a, b) => onEquator(pose(), a).z > onEquator(pose(), b).z ? a : b);
      expect(onEquator(pose(spin: 0.1), longitude).x, greaterThan(onEquator(pose(), longitude).x));
    });

    test('covers the whole disc with the side that faces the viewer', () {
      final mesh = SphereMesh(columns: 56, rows: 28)..update(pose(tilt: 23.4, spin: 2));
      var area = 0.0;
      final p = mesh.positions;
      final corners = mesh.visibleIndices;
      for (var i = 0; i < corners.length; i += 3) {
        final (a, b, c) = (corners[i] * 2, corners[i + 1] * 2, corners[i + 2] * 2);
        area += ((p[b] - p[a]) * (p[c + 1] - p[a + 1]) - (p[c] - p[a]) * (p[b + 1] - p[a + 1])).abs() / 2;
      }
      expect(area, closeTo(math.pi, 0.1));
      for (final i in corners) {
        expect(p[i * 2] * p[i * 2] + p[i * 2 + 1] * p[i * 2 + 1], lessThan(1.0001));
      }
    });

    test('is lit on the side of the light only', () {
      final mesh = SphereMesh(columns: 20, rows: 10)..update(pose(), light: const Vec3(1, 0, 0));
      int shadeAt(double x) {
        final nearest = mesh.visibleIndices.reduce(
          (a, b) => (mesh.positions[a * 2] - x).abs() < (mesh.positions[b * 2] - x).abs() ? a : b,
        );
        return mesh.shades[nearest] & 0xFF;
      }

      expect(shadeAt(0.95), greaterThan(shadeAt(-0.95) + 100));
      mesh.update(pose());
      expect({for (final shade in mesh.shades) shade & 0xFFFFFFFF}, {0xFFFFFFFF}, reason: 'the Sun shines by itself');
    });
  });

  group('rings', () {
    final north = pose(tilt: 26.7).north;
    final front = ringHalf(north, inFront: true);
    final back = ringHalf(north, inFront: false);

    test('have two halves that meet', () {
      for (var i = 0; i < 4; i++) {
        expect(front[i], closeTo(back[i], 1e-6));
        expect(front[front.length - 1 - i], closeTo(back[back.length - 1 - i], 1e-6));
      }
    });

    test('pass below the planet in front and above it behind', () {
      final middle = front.length ~/ 8 * 4;
      expect(front[middle + 3], greaterThan(0));
      expect(back[middle + 3], lessThan(0));
    });

    test('can be seen exactly from above and from the side', () {
      for (final axis in const [Vec3(0, 0, 1), Vec3(0, 1, 0)]) {
        expect(ringHalf(axis, inFront: true).every((value) => value.isFinite), isTrue);
      }
    });
  });
}

import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/data/planets_data.dart';
import 'package:solar_system_flutter/models/planet.dart';
import 'package:solar_system_flutter/scene/orbits.dart';
import 'package:solar_system_flutter/scene/scene_camera.dart';
import 'package:solar_system_flutter/scene/scene_fit.dart';

void main() {
  const area = Rect.fromLTRB(0, 0, 800, 600);
  final fit = SceneFit(area, planets);
  final Planet saturn = planets[5];

  SceneCamera camera() => SceneCamera(fit);

  /// The same stretch of time, cut into frames.
  void run(SceneCamera camera, double seconds, {int fps = 60, double from = 0, bool orbiting = true}) {
    final frames = (seconds * fps).round();
    for (var i = 1; i <= frames; i++) {
      camera.advance(1 / fps, orbiting ? from + i / fps : from);
    }
  }

  void expectNear(Offset actual, Offset expected, [double tolerance = 1e-6]) =>
      expect((actual - expected).distance, lessThan(tolerance), reason: '$actual, not $expected');

  test('the picture after a second is the same at 20 and at 120 frames per second', () {
    final slow = camera()
      ..follow(saturn, 0)
      ..fling(400);
    final fast = camera()
      ..follow(saturn, 0)
      ..fling(400);
    run(slow, 1, fps: 20);
    run(fast, 1, fps: 120);
    expect(slow.zoom, closeTo(fast.zoom, 1e-6));
    expect(slow.tilt, closeTo(fast.tilt, 1e-6));
    expect(slow.rotation, closeTo(fast.rotation, 1e-6));
    expectNear(slow.projection.pan, fast.projection.pan);
  });

  test('follows a planet along its orbit', () {
    final c = camera()..follow(saturn, 0);
    run(c, 5);
    expectNear(c.projection.toScreen(planetPosition(saturn, 5)), area.center, 0.1);
    expect(c.zoom, closeTo(fit.focusZoom(saturn), 1e-6));
    expect(c.isMoving, isFalse);
  });

  test('turning the view keeps the planet in the middle', () {
    final c = camera()..follow(saturn, 0);
    run(c, 5);
    c
      ..drag(const Offset(120, 40))
      ..fling(600);
    run(c, 2, from: 5);
    expect(c.followed, saturn);
    expectNear(c.projection.toScreen(planetPosition(saturn, 7)), area.center, 0.1);
  });

  test('the near side moves with the finger', () {
    final c = camera();
    final near = c.projection.toWorldStep(const Offset(0, 50));
    final before = c.projection.toScreen(near);
    c.drag(const Offset(30, 0));
    expect(c.projection.toScreen(near).dx, greaterThan(before.dx));
  });

  test('tilt stays between the side and straight above', () {
    final c = camera()..drag(const Offset(0, 5000));
    expect(c.tilt, SceneCamera.maxTilt);
    c.drag(const Offset(0, -5000));
    expect(c.tilt, SceneCamera.minTilt);
  });

  test('a hard fling is limited and comes to rest', () {
    final c = camera()..fling(100000);
    final before = c.rotation;
    run(c, 1);
    expect(c.rotation - before, lessThan(SceneCamera.maxSpin));
    run(c, 5);
    expect(c.isMoving, isFalse);
  });

  group('zooming', () {
    test('keeps the point under the fingers where it is', () {
      final c = camera();
      const focus = Offset(520, 350);
      final world = c.projection.toWorldStep(focus - area.center);
      c.zoomBy(1.8, focus: focus, easing: false);
      expectNear(c.projection.toScreen(world), focus, 0.01);
      c.zoomBy(1.5, focus: focus);
      run(c, 5);
      expectNear(c.projection.toScreen(world), focus, 0.1);
    });

    test('has limits', () {
      final c = camera()..zoomBy(1e9, easing: false);
      expect(c.zoom, SceneCamera.maxZoom);
      c.zoomBy(1e-9, easing: false);
      expect(c.zoom, SceneCamera.minZoom);
    });

    test('out leads back to the Sun', () {
      final c = camera();
      for (var i = 0; i < 5; i++) {
        c.zoomBy(2, focus: const Offset(790, 590), easing: false);
      }
      for (var i = 0; i < 5; i++) {
        c.zoomBy(0.5, focus: const Offset(10, 10), easing: false);
      }
      expectNear(c.projection.toScreen(Offset.zero), area.center, 0.01);
    });

    test('on a followed planet keeps it in the middle', () {
      final c = camera()..follow(saturn, 0);
      run(c, 5, orbiting: false);
      c.zoomBy(1.5, focus: const Offset(10, 10));
      run(c, 5, orbiting: false);
      expectNear(c.projection.toScreen(planetPosition(saturn, 0)), area.center, 0.1);
    });
  });

  test('the overview comes back from anywhere, without unwinding the turns', () {
    final c = camera()
      ..follow(saturn, 0)
      ..drag(const Offset(5000, 100));
    run(c, 2);
    c.showOverview();
    expect((c.rotation - SceneCamera.initialRotation) / (2 * math.pi), greaterThan(1));
    final before = c.rotation;
    run(c, 5);
    expect((c.rotation - before).abs(), lessThanOrEqualTo(math.pi + 1e-6));
    expect(c.zoom, 1);
    expect(c.tilt, fit.tilt);
    expect(c.followed, isNull);
    expectNear(c.projection.toScreen(Offset.zero), area.center);
  });

  test('a new window size keeps what the user looks at', () {
    final smaller = SceneFit(const Rect.fromLTRB(0, 0, 390, 700), planets);
    final overview = camera()..refit(smaller);
    expect(overview.zoom, 1);
    expect(overview.tilt, smaller.tilt);

    final close = camera()
      ..follow(saturn, 0)
      ..jump()
      ..refit(smaller);
    expect(close.zoom, closeTo(smaller.focusZoom(saturn), 1e-6));
    expectNear(close.projection.toScreen(planetPosition(saturn, 0)), smaller.center);
  });
}

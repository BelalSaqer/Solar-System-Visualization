import 'dart:ui' show Offset, Rect;

import '../models/planet.dart';
import 'display_scale.dart';
import 'hit_testing.dart';
import 'orbits.dart';
import 'projection.dart';
import 'scene_camera.dart';
import 'scene_fit.dart';

/// The Sun ([planet] is null) or a planet, as it appears on the screen.
class SceneBody {
  final Planet? planet;
  final Offset center;
  final double radius;

  const SceneBody(this.planet, this.center, this.radius);
}

/// The state of the moving picture: the time, the camera and the planets.
class SolarScene {
  final List<Planet> planets;
  final SceneCamera camera;

  double _simTime = 0;

  SolarScene(this.planets, Rect area) : camera = SceneCamera(SceneFit(area, planets));

  /// Seconds that the planets have moved.
  double get simTime => _simTime;

  void fitTo(Rect area) {
    final fit = SceneFit(area, planets);
    if (fit != camera.fit) camera.refit(fit);
  }

  /// Flies to the planet called [name], or to the whole system.
  void show(String? name) {
    final planet = findPlanetByName(name, planets);
    planet == null ? camera.showOverview() : camera.follow(planet, _simTime);
  }

  void advance(double dt, {required bool orbiting}) {
    if (orbiting) _simTime += dt;
    camera.advance(dt, _simTime);
  }

  /// The Sun and the planets, farthest first. Drawn in this order, the near
  /// ones cover the far ones.
  List<SceneBody> bodiesByDepth() {
    final projection = camera.projection;
    final bodies = [
      (depth: projection.depthOf(Offset.zero), body: _sun(projection)),
      for (final planet in planets)
        (depth: projection.depthOf(planetPosition(planet, _simTime)), body: _body(planet, projection)),
    ]..sort((a, b) => a.depth.compareTo(b.depth));
    return [for (final entry in bodies) entry.body];
  }

  Planet? planetAt(Offset point) {
    final projection = camera.projection;
    final targets = [for (final planet in planets) _body(planet, projection)];
    return nearestTarget(point, [for (final t in targets) (center: t.center, radius: t.radius, value: t.planet!)]);
  }

  SceneBody _sun(SceneProjection projection) =>
      SceneBody(null, projection.toScreen(Offset.zero), camera.fit.sunRadius * projection.scale);

  SceneBody _body(Planet planet, SceneProjection projection) => SceneBody(
    planet,
    projection.toScreen(planetPosition(planet, _simTime)),
    displayBodyRadius(planet.size) * projection.scale,
  );
}

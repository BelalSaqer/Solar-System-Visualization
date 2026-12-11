import 'dart:math' as math;
import 'dart:ui';

import '../scene/lighting.dart';
import '../scene/orbits.dart';
import '../scene/projection.dart';
import '../scene/solar_scene.dart';
import '../scene/sphere_mesh.dart';
import '../scene/vec3.dart';
import 'globe_painter.dart';
import 'orbits_layer.dart' show selectionColor;
import 'rings_layer.dart';
import 'texture_store.dart';

/// Draws planets with their rings and moons.
class PlanetsLayer {
  static const Color _moonColor = Color(0xFFA8A49E);

  final TextureStore _textures;
  final GlobePainter _globes;

  PlanetsLayer(this._textures, this._globes);

  /// Draws one planet, from its far side to its near side.
  void paint(Canvas canvas, SceneBody body, SceneProjection projection, double simTime, {required bool selected}) {
    final planet = body.planet!;
    final light = lightDirection(planetPosition(planet, simTime), projection);
    final pose = GlobePose.of(
      tiltDegrees: planet.axialTiltDegrees,
      spin: simTime * planet.rotationSpeed,
      projection: projection,
    );

    if (selected) _paintSelection(canvas, body);
    _paintMoons(canvas, body, projection, simTime, light, inFront: false);
    _paintRings(canvas, body, pose.north, inFront: false);
    _globes.paint(
      canvas,
      body.center,
      body.radius,
      pose,
      map: _textures[planet.texture],
      color: planet.color,
      light: light,
    );
    _paintRings(canvas, body, pose.north, inFront: true);
    _paintMoons(canvas, body, projection, simTime, light, inFront: true);
  }

  void _paintRings(Canvas canvas, SceneBody body, Vec3 north, {required bool inFront}) {
    final texture = body.planet!.ringTexture;
    if (texture == null) return;
    paintRingHalf(canvas, body.center, body.radius, north, inFront: inFront, strip: _textures[texture]);
  }

  void _paintMoons(
    Canvas canvas,
    SceneBody body,
    SceneProjection projection,
    double simTime,
    Vec3 light, {
    required bool inFront,
  }) {
    final planet = body.planet!;
    for (var i = 0; i < planet.moons.length; i++) {
      final moon = planet.moons[i];
      final position = moonPosition(planet, i, simTime);
      final fromPlanet = projection.toView(Vec3(position.dx, position.dy, 0));
      if ((fromPlanet.z >= 0) != inFront) continue;
      _globes.paint(
        canvas,
        body.center + Offset(fromPlanet.x, -fromPlanet.y) * projection.scale,
        math.max(moon.size / planet.size * body.radius, 1),
        // Like our Moon, a moon always shows its planet the same side.
        GlobePose.of(tiltDegrees: 0, spin: moonAngle(planet, i, simTime), projection: projection),
        map: _textures[moon.texture],
        color: _moonColor,
        light: light,
      );
    }
  }

  /// A soft glow and a thin line around the selected planet.
  void _paintSelection(Canvas canvas, SceneBody body) {
    final glowRadius = body.radius + 14;
    final glow = Gradient.radial(
      body.center,
      glowRadius,
      [selectionColor.withValues(alpha: 0.5), selectionColor.withValues(alpha: 0)],
      [body.radius / glowRadius, 1],
    );
    canvas.drawCircle(body.center, glowRadius, Paint()..shader = glow);
    canvas.drawCircle(
      body.center,
      body.radius + 1.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = selectionColor,
    );
  }
}

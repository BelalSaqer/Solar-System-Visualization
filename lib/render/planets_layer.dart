import 'dart:math' as math;
import 'dart:ui';

import '../models/planet.dart';
import '../scene/lighting.dart';
import '../scene/orbits.dart';
import '../scene/projection.dart';
import '../scene/ring_mesh.dart' show ringOuterRadius;
import '../scene/solar_scene.dart';
import '../scene/sphere_mesh.dart';
import '../scene/vec3.dart';
import 'globe_painter.dart';
import 'name_labels.dart';
import 'orbits_layer.dart' show selectionColor;
import 'rings_layer.dart';
import 'texture_store.dart';

enum _NamePlace { below, above, none }

/// Draws planets with their rings and moons.
class PlanetsLayer {
  static const Color _moonColor = Color(0xFFA8A49E);

  final TextureStore _textures;
  final GlobePainter _globes;
  final NameLabels _labels;

  /// Where the name of the selected planet was in the last frame.
  (Planet?, _NamePlace) _lastName = (null, _NamePlace.below);

  PlanetsLayer(this._textures, this._globes, this._labels);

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

  /// The name of the selected planet, below it and its rings, or above them if
  /// another of the [bodies] is there. Between two others it has no name, so
  /// that it never stands on the wrong one. While a part of the planet is in
  /// [area], so is the whole name.
  void paintName(
    Canvas canvas,
    SceneBody body,
    SceneProjection projection,
    double simTime, {
    required List<SceneBody> bodies,
    required String name,
    required LabelStyle style,
    required Rect area,
  }) {
    if (!area.overlaps(Rect.fromCircle(center: body.center, radius: body.radius))) return;
    final planet = body.planet!;
    var reach = 1.0;
    if (planet.ringTexture != null) {
      final north = GlobePose.of(
        tiltDegrees: planet.axialTiltDegrees,
        spin: simTime * planet.rotationSpeed,
        projection: projection,
      ).north;
      reach = math.max(1, ringOuterRadius * math.sqrt(math.max(0, 1 - north.y * north.y)));
    }

    const gap = 7.0;
    final label = _labels.get(name, selectionColor, style);
    Rect at(double top) =>
        Offset(
          (body.center.dx - label.width / 2).clamp(area.left, math.max(area.left, area.right - label.width)),
          top.clamp(area.top, math.max(area.top, area.bottom - label.height)),
        ) &
        label.size;
    final distance = body.radius * reach + gap;
    final places = {
      _NamePlace.below: at(body.center.dy + distance),
      _NamePlace.above: at(body.center.dy - distance - label.height),
    };

    final (lastPlanet, lastPlace) = _lastName;
    final last = lastPlanet == planet ? lastPlace : _NamePlace.below;
    // A new place needs some more room than the present one. Otherwise the
    // name could jump to and fro while another planet is just touching it.
    bool isFree(_NamePlace place, Rect rect) =>
        !bodies.any((other) => other.planet != planet && _touches(rect, other, margin: place == last ? 0 : 4));
    var place = _NamePlace.none;
    for (final MapEntry(key: candidate, value: rect) in places.entries) {
      if (!isFree(candidate, rect)) continue;
      place = candidate;
      label.paint(canvas, rect.topLeft);
      break;
    }
    _lastName = (planet, place);
  }

  static bool _touches(Rect rect, SceneBody body, {double margin = 0}) {
    final center = body.center;
    final nearest = Offset(center.dx.clamp(rect.left, rect.right), center.dy.clamp(rect.top, rect.bottom));
    return (nearest - center).distance < body.radius + margin;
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

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../data/planets_data.dart' show asteroidTextures, sunTexture;
import '../models/app_content.dart';
import '../models/planet.dart';
import '../scene/hit_testing.dart';
import '../scene/scene_fit.dart';
import '../scene/solar_scene.dart';
import 'background_layer.dart';
import 'belt_layer.dart';
import 'globe_painter.dart';
import 'missions_layer.dart';
import 'name_labels.dart';
import 'orbits_layer.dart';
import 'planets_layer.dart';
import 'sun_layer.dart';
import 'texture_store.dart';

/// Everything that is worth keeping between two frames.
class SceneLayers {
  final TextureStore textures;
  final BackgroundLayer background = BackgroundLayer();
  final BeltLayer belt = BeltLayer();
  final NameLabels labels = NameLabels();
  late final MissionsLayer missions = MissionsLayer(labels);
  final GlobePainter globes = GlobePainter();
  late final PlanetsLayer planets = PlanetsLayer(textures, globes, labels);

  /// [onChanged] is called when a new picture changes what is on the screen.
  SceneLayers(this.textures, List<Planet> planets, VoidCallback onChanged) {
    textures.addListener(() {
      onChanged();
      final maps = [for (final path in asteroidTextures) textures[path]].nonNulls.toList();
      if (maps.length == asteroidTextures.length) unawaited(belt.useMaps(maps, onChanged));
    });
    // As wide as the biggest globe needs: only half of a map is visible at once.
    for (final planet in planets) {
      textures.request(planet.texture, width: 1024);
      if (planet.ringTexture case final ring?) textures.request(ring, width: 1024);
      for (final moon in planet.moons) {
        textures.request(moon.texture, width: 512);
      }
    }
    textures.request(sunTexture, width: 512);
    for (final path in asteroidTextures) {
      textures.request(path, width: 256);
    }
  }

  void dispose() {
    textures.dispose();
    belt.dispose();
    labels.dispose();
  }
}

/// Paints the whole scene. The scene changes without a new painter; `repaint`
/// says when to look at it again.
class SolarSystemPainter extends CustomPainter {
  final SolarScene scene;
  final SceneLayers layers;

  /// The names of the planets and spacecraft.
  final AppContent content;

  /// Of the names. The scene itself is the same in every language.
  final TextDirection textDirection;
  final String? fontFamily;
  final String selectedPlanet;
  final ValueChanged<Planet> onSelectPlanet;
  final TextScaler textScaler;

  /// Where the planets were when the screen reader was told last.
  final int semanticsVersion;

  final SceneFit _fit;

  SolarSystemPainter({
    required this.scene,
    required this.layers,
    required this.content,
    required this.textDirection,
    required this.fontFamily,
    required this.selectedPlanet,
    required this.onSelectPlanet,
    required this.textScaler,
    required this.semanticsVersion,
    required Listenable super.repaint,
  }) : _fit = scene.camera.fit;

  @override
  void paint(Canvas canvas, Size size) {
    final projection = scene.camera.projection;
    final time = scene.simTime;
    final labelStyle = LabelStyle(textDirection, fontFamily, textScaler);
    canvas.clipRect(Offset.zero & size);
    layers.background.paint(canvas, size, time);
    paintOrbits(canvas, projection, scene.planets, selectedPlanet: selectedPlanet);
    layers.belt.paint(canvas, projection, time);
    layers.missions.paint(canvas, size, projection, scene.planets, time, content.missions, labelStyle);
    final bodies = scene.bodiesByDepth();
    for (final body in bodies) {
      if (body.planet == null) {
        paintSun(canvas, body, projection, time, layers.globes, map: layers.textures[sunTexture]);
      } else {
        layers.planets.paint(canvas, body, projection, time, selected: body.planet!.name == selectedPlanet);
      }
    }
    // Last, so that no other planet covers it.
    for (final body in bodies) {
      if (body.planet?.name != selectedPlanet) continue;
      layers.planets.paintName(
        canvas,
        body,
        projection,
        time,
        bodies: bodies,
        name: content.planetName(selectedPlanet),
        style: labelStyle,
        area: _fit.area.intersect(Offset.zero & size),
      );
    }
  }

  @override
  bool shouldRepaint(SolarSystemPainter oldDelegate) =>
      oldDelegate.scene != scene ||
      oldDelegate._fit != _fit ||
      oldDelegate.selectedPlanet != selectedPlanet ||
      oldDelegate.content != content ||
      oldDelegate.textDirection != textDirection ||
      oldDelegate.fontFamily != fontFamily ||
      oldDelegate.textScaler != textScaler;

  /// One button per planet. A planet outside the view gets its button at the
  /// edge, so a screen reader can always reach all of them.
  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) {
    final bodies = {for (final body in scene.bodiesByDepth()) ?body.planet: body};
    return [
      for (final (index, planet) in scene.planets.indexed)
        CustomPainterSemantics(
          key: ValueKey(planet.name),
          rect: _buttonRect(bodies[planet]!, size),
          properties: SemanticsProperties(
            label: content.planetName(planet.name),
            button: true,
            selected: planet.name == selectedPlanet,
            sortKey: OrdinalSortKey(index.toDouble()),
            textDirection: textDirection,
            onTap: () => onSelectPlanet(planet),
          ),
        ),
    ];
  };

  static Rect _buttonRect(SceneBody body, Size size) {
    final radius = math.min(math.max(body.radius, minHitRadius), math.max(size.shortestSide / 2, 1.0));
    final center = Offset(
      body.center.dx.clamp(radius, math.max(radius, size.width - radius)),
      body.center.dy.clamp(radius, math.max(radius, size.height - radius)),
    );
    return Rect.fromCircle(center: center, radius: radius);
  }

  @override
  bool shouldRebuildSemantics(SolarSystemPainter oldDelegate) =>
      shouldRepaint(oldDelegate) || oldDelegate.semanticsVersion != semanticsVersion;
}

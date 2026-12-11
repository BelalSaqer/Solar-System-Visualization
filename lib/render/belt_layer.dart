import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../scene/asteroid_belt.dart';
import '../scene/projection.dart';
import 'asteroid_atlas.dart';

/// The asteroid belt: all bodies in one draw call.
class BeltLayer {
  static const Color _plainColor = Color(0xFF8D857B);

  final List<Asteroid> _asteroids = createAsteroidBelt(sprites: asteroidSprites);

  late final Float32List _points = Float32List(_asteroids.length * 2);
  late final Float32List _transforms = Float32List(_asteroids.length * 4);
  late final Float32List _sprites = _createSpriteRects();

  final Future<Image> Function(List<Image> maps) _createAtlas;

  BeltLayer({this._createAtlas = createAsteroidAtlas});

  Image? _atlas;
  bool _atlasRequested = false;
  bool _disposed = false;

  /// Prepares the sprites from [maps] and calls [onReady]. Only the first call counts.
  /// If the sprites can't be made, the belt stays drawn as plain dots.
  Future<void> useMaps(List<Image> maps, VoidCallback onReady) async {
    if (_atlasRequested) return;
    _atlasRequested = true;
    final Image atlas;
    try {
      atlas = await _createAtlas(maps);
    } on Object {
      return;
    }
    if (_disposed) {
      atlas.dispose();
      return;
    }
    _atlas = atlas;
    onReady();
  }

  void paint(Canvas canvas, SceneProjection projection, double simTime) {
    final atlas = _atlas;
    if (atlas == null) {
      _paintPlain(canvas, projection, simTime);
      return;
    }
    final sun = projection.toScreen(Offset.zero);
    for (var i = 0; i < _asteroids.length; i++) {
      final asteroid = _asteroids[i];
      final place = projection.toScreen(asteroid.position(simTime));
      final size = math.max(asteroid.radius * projection.scale, 0.7) * 2 / asteroidSpriteSize;
      // The sprites are lit from the left, so their left side turns to the Sun.
      final fromSun = place - sun;
      final length = math.max(fromSun.distance, 1e-6);
      final cos = size * fromSun.dx / length;
      final sin = size * fromSun.dy / length;
      const middle = asteroidSpriteSize / 2;
      _transforms[i * 4] = cos;
      _transforms[i * 4 + 1] = sin;
      _transforms[i * 4 + 2] = place.dx - cos * middle + sin * middle;
      _transforms[i * 4 + 3] = place.dy - sin * middle - cos * middle;
    }
    final paint = Paint()..filterQuality = FilterQuality.medium;
    canvas.drawRawAtlas(atlas, _transforms, _sprites, null, null, null, paint);
  }

  void _paintPlain(Canvas canvas, SceneProjection projection, double simTime) {
    for (var i = 0; i < _asteroids.length; i++) {
      final place = projection.toScreen(_asteroids[i].position(simTime));
      _points[i * 2] = place.dx;
      _points[i * 2 + 1] = place.dy;
    }
    final paint = Paint()
      ..color = _plainColor
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(0.44 * projection.scale, 1.4);
    canvas.drawRawPoints(PointMode.points, _points, paint);
  }

  Float32List _createSpriteRects() {
    final rects = Float32List(_asteroids.length * 4);
    for (var i = 0; i < _asteroids.length; i++) {
      final rect = asteroidSpriteRect(_asteroids[i].sprite);
      rects.setAll(i * 4, [rect.left, rect.top, rect.right, rect.bottom]);
    }
    return rects;
  }

  void dispose() {
    _disposed = true;
    _atlas?.dispose();
  }
}

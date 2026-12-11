import 'dart:math' as math;
import 'dart:typed_data';

import 'lighting.dart';
import 'projection.dart';
import 'vec3.dart';

/// How a globe is turned, as its three own axes in view space: where 0 and 90
/// degrees east are, and its north pole.
class GlobePose {
  final Vec3 zeroEast;
  final Vec3 ninetyEast;
  final Vec3 north;

  const GlobePose(this.zeroEast, this.ninetyEast, this.north);

  /// A globe whose axis leans [tiltDegrees], turned around that axis by [spin]
  /// radians. Positive is the direction in which Earth turns.
  factory GlobePose.of({required double tiltDegrees, required double spin, required SceneProjection projection}) {
    // The compass direction the axes lean to is free. With this one Saturn's
    // rings and Uranus lean to the right and to the viewer at the first visit.
    const leanDirection = math.pi / 4;
    final tilt = tiltDegrees * math.pi / 180;
    final lean = Vec3(math.cos(leanDirection), math.sin(leanDirection), 0);
    final north = lean * math.sin(tilt) + Vec3(0, 0, math.cos(tilt));
    final side = lean * math.cos(tilt) + Vec3(0, 0, -math.sin(tilt));
    final back = north.cross(side);
    return GlobePose(
      projection.toView(side * math.cos(spin) + back * math.sin(spin)),
      projection.toView(back * math.cos(spin) + side * -math.sin(spin)),
      projection.toView(north),
    );
  }

  /// The surface point at [longitude] and [latitude] (radians), for a globe of radius 1.
  Vec3 surfacePoint(double longitude, double latitude) =>
      zeroEast * (math.cos(latitude) * math.cos(longitude)) +
      ninetyEast * (math.cos(latitude) * math.sin(longitude)) +
      north * math.sin(latitude);
}

/// A globe of radius 1 as triangles, for a map picture that shows longitude from
/// left to right and latitude from top to bottom.
///
/// The fixed parts are calculated once. [update] turns the globe and fills the
/// buffers again, without new memory for each frame.
class SphereMesh {
  final int columns;
  final int rows;

  /// Two per vertex, as a share (0 to 1) of the picture's width and height.
  final Float32List mapPoints;

  /// Two per vertex: the place on the screen, y down, relative to the centre.
  final Float32List positions;

  /// One grey ARGB value per vertex.
  final Int32List shades;

  final Float32List _unitPoints;
  final Float32List _heights;
  final Uint16List _indices;
  int _indexCount = 0;

  SphereMesh({required this.columns, required this.rows})
    : mapPoints = Float32List((columns + 1) * (rows + 1) * 2),
      positions = Float32List((columns + 1) * (rows + 1) * 2),
      shades = Int32List((columns + 1) * (rows + 1)),
      _unitPoints = Float32List((columns + 1) * (rows + 1) * 3),
      _heights = Float32List((columns + 1) * (rows + 1)),
      _indices = Uint16List(columns * rows * 6) {
    var i = 0;
    for (var row = 0; row <= rows; row++) {
      final latitude = math.pi / 2 - math.pi * row / rows;
      // The last column is the first one again, so the map has both its edges there.
      for (var column = 0; column <= columns; column++, i++) {
        final longitude = 2 * math.pi * column / columns - math.pi;
        mapPoints[i * 2] = column / columns;
        mapPoints[i * 2 + 1] = row / rows;
        _unitPoints[i * 3] = math.cos(latitude) * math.cos(longitude);
        _unitPoints[i * 3 + 1] = math.cos(latitude) * math.sin(longitude);
        _unitPoints[i * 3 + 2] = math.sin(latitude);
      }
    }
  }

  /// The corners of the triangles on the side of the viewer.
  Uint16List get visibleIndices => Uint16List.sublistView(_indices, 0, _indexCount);

  /// [light] is the direction to the Sun, or null for a body that shines itself.
  void update(GlobePose pose, {Vec3? light}) {
    final a = pose.zeroEast, b = pose.ninetyEast, c = pose.north;
    for (var i = 0; i < shades.length; i++) {
      final u = _unitPoints[i * 3], v = _unitPoints[i * 3 + 1], w = _unitPoints[i * 3 + 2];
      final x = a.x * u + b.x * v + c.x * w;
      final y = a.y * u + b.y * v + c.y * w;
      final z = a.z * u + b.z * v + c.z * w;
      // A vertex just behind the edge moves onto it, so the outline stays round.
      final toEdge = z < 0 ? 1 / math.max(math.sqrt(x * x + y * y), 1e-6) : 1.0;
      positions[i * 2] = x * toEdge;
      positions[i * 2 + 1] = -y * toEdge;
      _heights[i] = z;
      final shade = light == null ? 255 : (255 * brightness(x * light.x + y * light.y + z * light.z)).round();
      shades[i] = 0xFF000000 | shade << 16 | shade << 8 | shade;
    }
    _indexCount = 0;
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final topLeft = row * (columns + 1) + column;
        final bottomLeft = topLeft + columns + 1;
        _addTriangle(topLeft, bottomLeft, topLeft + 1);
        _addTriangle(topLeft + 1, bottomLeft, bottomLeft + 1);
      }
    }
  }

  void _addTriangle(int a, int b, int c) {
    if (_heights[a] <= 0 && _heights[b] <= 0 && _heights[c] <= 0) return;
    _indices[_indexCount++] = a;
    _indices[_indexCount++] = b;
    _indices[_indexCount++] = c;
  }
}

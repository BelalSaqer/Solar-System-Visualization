import 'dart:typed_data';
import 'dart:ui';

import '../scene/sphere_mesh.dart';
import '../scene/vec3.dart';

/// An image shader that shows its picture in its own pixels: the identity matrix.
final Float64List unscaledImage = Float64List(16)
  ..[0] = 1
  ..[5] = 1
  ..[10] = 1
  ..[15] = 1;

/// Draws the Sun, planets and moons as globes.
class GlobePainter {
  /// Small globes need fewer triangles.
  final SphereMesh _coarse = SphereMesh(columns: 20, rows: 10);
  final SphereMesh _fine = SphereMesh(columns: 56, rows: 28);

  /// The map points in pixels of the picture, for each mesh and picture size.
  final Map<(SphereMesh, int, int), Float32List> _mapPoints = {};

  /// Draws [map] on a globe, or the plain [color] while [map] is null.
  /// [light] is the direction to the Sun, or null for a body that shines itself.
  void paint(
    Canvas canvas,
    Offset center,
    double radius,
    GlobePose pose, {
    required Image? map,
    required Color color,
    Vec3? light,
  }) {
    final mesh = radius < 24 ? _coarse : _fine;
    mesh.update(pose, light: light);
    final vertices = Vertices.raw(
      VertexMode.triangles,
      mesh.positions,
      textureCoordinates: map == null ? null : _mapPointsFor(mesh, map),
      colors: mesh.shades,
      indices: mesh.visibleIndices,
    );
    final paint = Paint()..color = color;
    final shader = map == null
        ? null
        : ImageShader(map, TileMode.repeated, TileMode.clamp, unscaledImage, filterQuality: FilterQuality.medium);
    if (shader != null) paint.shader = shader;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(radius);
    // Triangles have hard, stepped edges. The clip gives the outline a smooth one.
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 0.995)));
    canvas.drawVertices(vertices, BlendMode.modulate, paint);
    canvas.restore();
    vertices.dispose();
    shader?.dispose();
  }

  Float32List _mapPointsFor(SphereMesh mesh, Image map) =>
      _mapPoints[(mesh, map.width, map.height)] ??= Float32List.fromList([
        for (var i = 0; i < mesh.mapPoints.length; i += 2) ...[
          mesh.mapPoints[i] * map.width,
          mesh.mapPoints[i + 1] * map.height,
        ],
      ]);
}

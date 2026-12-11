import 'dart:ui';

import '../scene/ring_mesh.dart';
import '../scene/vec3.dart';
import 'globe_painter.dart' show unscaledImage;

/// Draws one half of a planet's rings: the back half before the planet, the
/// front half after it.
void paintRingHalf(Canvas canvas, Offset center, double radius, Vec3 north, {required bool inFront, Image? strip}) {
  final vertices = Vertices.raw(
    VertexMode.triangleStrip,
    ringHalf(north, inFront: inFront),
    textureCoordinates: strip == null ? null : ringMapPoints(strip.width.toDouble(), strip.height.toDouble()),
  );
  final paint = Paint()..color = const Color(0x80B8A888);
  final shader = strip == null
      ? null
      : ImageShader(strip, TileMode.clamp, TileMode.clamp, unscaledImage, filterQuality: FilterQuality.medium);
  if (shader != null) {
    paint
      ..shader = shader
      ..color = const Color(0xFFFFFFFF);
  }
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(radius);
  canvas.drawVertices(vertices, BlendMode.srcOver, paint);
  canvas.restore();
  vertices.dispose();
  shader?.dispose();
}

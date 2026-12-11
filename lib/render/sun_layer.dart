import 'dart:ui';

import '../scene/projection.dart';
import '../scene/solar_scene.dart';
import '../scene/sphere_mesh.dart';
import 'globe_painter.dart';

const Color _sunColor = Color(0xFFFDB813);

void paintSun(
  Canvas canvas,
  SceneBody sun,
  SceneProjection projection,
  double simTime,
  GlobePainter globes, {
  Image? map,
}) {
  final glowRadius = sun.radius * 2.6;
  final glow = Gradient.radial(
    sun.center,
    glowRadius,
    [_sunColor.withValues(alpha: 0.7), _sunColor.withValues(alpha: 0.2), _sunColor.withValues(alpha: 0)],
    const [0.35, 0.6, 1],
  );
  canvas.drawCircle(sun.center, glowRadius, Paint()..shader = glow);

  final pose = GlobePose.of(tiltDegrees: 7, spin: simTime * 0.05, projection: projection);
  globes.paint(canvas, sun.center, sun.radius, pose, map: map, color: _sunColor);
}

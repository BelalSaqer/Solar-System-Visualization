import 'dart:ui';

import '../models/planet.dart';
import '../scene/display_scale.dart';
import '../scene/projection.dart';

const Color selectionColor = Color(0xFF4A9EFF);

void paintOrbits(Canvas canvas, SceneProjection projection, List<Planet> planets, {required String selectedPlanet}) {
  final sun = projection.toScreen(Offset.zero);
  for (final planet in planets) {
    final selected = planet.name == selectedPlanet;
    final radius = displayOrbitRadius(planet.distanceFromSun) * projection.scale;
    canvas.drawOval(
      Rect.fromCenter(center: sun, width: radius * 2, height: radius * 2 * projection.tilt),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = selected ? 1.6 : 1
        ..color = selected ? selectionColor.withValues(alpha: 0.6) : const Color(0x38FFFFFF),
    );
  }
}

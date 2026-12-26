import 'dart:ui';

import '../models/planet.dart';
import '../scene/missions.dart';
import '../scene/projection.dart';
import 'name_labels.dart';

/// The curves of the spacecraft, and a labelled dot for where each one is.
class MissionsLayer {
  static const int _steps = 48;

  final NameLabels _labels;

  MissionsLayer(this._labels);

  void paint(
    Canvas canvas,
    Size size,
    SceneProjection projection,
    List<Planet> planets,
    double simTime,
    Map<String, String> names,
    LabelStyle style,
  ) {
    for (final mission in spaceMissions) {
      Offset place(double progress) => projection.toScreen(mission.position(progress, planets, simTime));

      final path = Path()..moveTo(place(0).dx, place(0).dy);
      for (var i = 1; i <= _steps; i++) {
        final point = place(i / _steps);
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = mission.color.withValues(alpha: 0.45),
      );

      final marker = place(missionProgress(simTime));
      if (!(Offset.zero & size).contains(marker)) continue;
      canvas.drawCircle(marker, 3, Paint()..color = mission.color);
      _paintLabel(canvas, size, names[mission.name]!, mission.color, style, marker);
    }
  }

  void _paintLabel(Canvas canvas, Size size, String name, Color color, LabelStyle style, Offset marker) {
    final label = _labels.get(name, color, style);
    // On the left of the dot when there is no room on the right.
    const gap = 7.0;
    final fitsRight = marker.dx + gap + label.width < size.width;
    label.paint(
      canvas,
      Offset(fitsRight ? marker.dx + gap : marker.dx - gap - label.width, marker.dy - label.height / 2),
    );
  }
}

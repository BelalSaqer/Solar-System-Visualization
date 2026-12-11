import 'dart:ui';

import 'package:flutter/painting.dart' show TextPainter, TextScaler, TextSpan, TextStyle;

import '../models/planet.dart';
import '../scene/missions.dart';
import '../scene/projection.dart';

/// The curves of the spacecraft, and a labelled dot for where each one is.
class MissionsLayer {
  static const int _steps = 48;

  final Map<String, TextPainter> _labels = {};
  TextScaler _textScaler = TextScaler.noScaling;

  void paint(
    Canvas canvas,
    Size size,
    SceneProjection projection,
    List<Planet> planets,
    double simTime,
    TextScaler textScaler,
  ) {
    if (textScaler != _textScaler) {
      _clearLabels();
      _textScaler = textScaler;
    }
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
      _paintLabel(canvas, size, mission, marker);
    }
  }

  void _paintLabel(Canvas canvas, Size size, SpaceMission mission, Offset marker) {
    final label = _labels[mission.name] ??= TextPainter(
      text: TextSpan(
        text: mission.name,
        style: TextStyle(
          color: mission.color,
          fontSize: 11,
          shadows: const [Shadow(blurRadius: 3), Shadow(blurRadius: 3)],
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: _textScaler,
    )..layout();

    // On the left of the dot when there is no room on the right.
    const gap = 7.0;
    final fitsRight = marker.dx + gap + label.width < size.width;
    label.paint(
      canvas,
      Offset(fitsRight ? marker.dx + gap : marker.dx - gap - label.width, marker.dy - label.height / 2),
    );
  }

  void _clearLabels() {
    for (final label in _labels.values) {
      label.dispose();
    }
    _labels.clear();
  }

  void dispose() => _clearLabels();
}

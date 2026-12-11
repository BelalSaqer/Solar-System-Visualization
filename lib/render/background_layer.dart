import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

/// The dark sky and its twinkling stars.
class BackgroundLayer {
  static const int _starCount = 240;

  /// Stars of one group share their size and twinkle together, so a group is a
  /// single draw call.
  static const int _groupCount = 6;

  /// Two per star, as a share of the width and height.
  final List<Float32List> _groups = _createStars();

  Size? _size;
  late List<Float32List> _pixels;

  void paint(Canvas canvas, Size size, double simTime) {
    final sky = Gradient.radial(size.center(Offset.zero), size.longestSide * 0.75, const [
      Color(0xFF10071F),
      Color(0xFF020204),
    ]);
    canvas.drawRect(Offset.zero & size, Paint()..shader = sky);

    if (size != _size) {
      _size = size;
      _pixels = [
        for (final group in _groups)
          Float32List.fromList([
            for (var i = 0; i < group.length; i += 2) ...[group[i] * size.width, group[i + 1] * size.height],
          ]),
      ];
    }
    for (var i = 0; i < _groupCount; i++) {
      final twinkle = 0.6 + 0.3 * math.sin(simTime * 1.5 + i * 2 * math.pi / _groupCount);
      final paint = Paint()
        ..color = Color.fromRGBO(255, 255, 255, twinkle)
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1 + 2.4 * i / _groupCount;
      canvas.drawRawPoints(PointMode.points, _pixels[i], paint);
    }
  }

  static List<Float32List> _createStars() {
    final random = math.Random(7);
    return [
      for (var i = 0; i < _groupCount; i++)
        Float32List.fromList([for (var j = 0; j < _starCount ~/ _groupCount * 2; j++) random.nextDouble()]),
    ];
  }
}

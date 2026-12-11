import 'dart:math' as math;
import 'dart:ui';

const int asteroidSprites = 8;
const double asteroidSpriteSize = 48;

/// The place of a sprite in the picture from [createAsteroidAtlas].
Rect asteroidSpriteRect(int sprite) =>
    Rect.fromLTWH(sprite * asteroidSpriteSize, 0, asteroidSpriteSize, asteroidSpriteSize);

/// Draws a row of small asteroids into one picture, cut out of [maps].
///
/// Cutting out is slow, so it happens once. Every frame then copies the finished
/// sprites. Each one is lit from its left side.
Future<Image> createAsteroidAtlas(List<Image> maps) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  final random = math.Random(5);
  for (var i = 0; i < asteroidSprites; i++) {
    final rect = asteroidSpriteRect(i);
    final outline = _rockOutline(rect.center, asteroidSpriteSize / 2 - 1, random);
    final map = maps[i % maps.length];
    final side = map.height / 2;
    final source = Rect.fromLTWH(random.nextDouble() * (map.width - side), side / 2, side, side);

    canvas.save();
    canvas.clipPath(outline);
    canvas.drawImageRect(map, source, rect, Paint()..filterQuality = FilterQuality.medium);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = Gradient.linear(rect.centerLeft, rect.centerRight, const [Color(0x00000000), Color(0xC0000000)]),
    );
    canvas.restore();
  }
  final picture = recorder.endRecording();
  try {
    return await picture.toImage((asteroidSpriteSize * asteroidSprites).toInt(), asteroidSpriteSize.toInt());
  } finally {
    picture.dispose();
  }
}

/// Nearly a circle, with a few soft dents.
Path _rockOutline(Offset center, double radius, math.Random random) {
  final phase = random.nextDouble() * 2 * math.pi;
  final path = Path();
  const corners = 24;
  for (var i = 0; i < corners; i++) {
    final angle = 2 * math.pi * i / corners;
    final dent = 0.07 * math.sin(2 * angle + phase) + 0.05 * math.sin(3 * angle - phase);
    final point = center + Offset.fromDirection(angle, radius * (0.88 + dent));
    i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
  }
  return path..close();
}

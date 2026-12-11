import 'dart:math' as math;
import 'dart:ui' show Offset, Rect;

import '../models/planet.dart';
import 'display_scale.dart';

/// The overview: where the solar system goes and how big it is, so that it
/// fills the free part of the view in portrait and in landscape.
class SceneFit {
  static const double minTilt = 0.4;
  static const double maxTilt = 0.85;

  /// Below this width the system uses the full width, also behind the zoom
  /// buttons. Above it there is room for both.
  static const double _phoneWidth = 600;
  static const double _margin = 12;
  static const double _marginBesideButtons = 64;

  final Rect area;

  /// Pixels per display unit at zoom 1.
  final double scale;

  /// High views are seen more from above and wide views more from the side,
  /// because that is the shape of the space they have.
  final double tilt;

  /// The outermost orbit plus some air, in display units.
  final double systemRadius;

  /// The Sun's radius in display units. In a flat view it shrinks, so the
  /// innermost planet passes in front of space and not in front of the Sun.
  final double sunRadius;

  const SceneFit._(this.area, this.scale, this.tilt, this.systemRadius, this.sunRadius);

  factory SceneFit(Rect area, List<Planet> planets) {
    final orbits = [for (final planet in planets) displayOrbitRadius(planet.distanceFromSun)];
    final systemRadius = orbits.reduce(math.max) + 2;

    final sideMargin = area.width < _phoneWidth ? _margin : _marginBesideButtons;
    final halfWidth = math.max(area.width / 2 - sideMargin, 1.0);
    final halfHeight = math.max(area.height / 2 - _margin, 1.0);
    final tilt = (halfHeight / halfWidth).clamp(minTilt, maxTilt);
    final scale = math.min(halfWidth, halfHeight / tilt) / systemRadius;

    var sunRadius = sunDisplayRadius;
    for (final planet in planets) {
      const gap = 0.5;
      final nearestToSun = displayOrbitRadius(planet.distanceFromSun) * tilt - displayBodyRadius(planet.size) - gap;
      sunRadius = math.min(sunRadius, nearestToSun);
    }
    return SceneFit._(area, scale, tilt, systemRadius, sunRadius);
  }

  Offset get center => area.center;

  /// The zoom that shows [planet] big enough to see its surface, but with its
  /// rings and moons still inside the free area.
  double focusZoom(Planet planet) {
    const shareOfArea = 0.16;
    return math.max(area.shortestSide, 1) * shareOfArea / (displayBodyRadius(planet.size) * scale);
  }

  @override
  bool operator ==(Object other) =>
      other is SceneFit && other.area == area && other.scale == scale && other.sunRadius == sunRadius;

  @override
  int get hashCode => Object.hash(area, scale, sunRadius);
}

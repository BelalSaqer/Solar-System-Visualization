import 'dart:math' as math;
import 'dart:ui' show Offset;

/// Half of the 48 px that a finger needs.
const double minHitRadius = 24;

/// The value of the target nearest to [point], or null when none is close
/// enough. Neighbours may overlap, so the nearest one wins.
T? nearestTarget<T>(Offset point, Iterable<({Offset center, double radius, T value})> targets) {
  T? nearest;
  var nearestDistance = double.infinity;
  for (final target in targets) {
    final distance = (target.center - point).distance;
    if (distance <= math.max(target.radius, minHitRadius) && distance < nearestDistance) {
      nearest = target.value;
      nearestDistance = distance;
    }
  }
  return nearest;
}

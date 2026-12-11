import 'dart:math' as math;

/// The Sun's radius in display units. [SceneFit] may make it smaller.
const double sunDisplayRadius = 5;

const double _neptuneDistance = 54;
const double _plutoDistance = 85;

/// How far from the Sun something at [distance] (see `Planet.distanceFromSun`) is drawn.
///
/// Drawn as they are, Pluto's far orbit would leave the other eight planets a
/// small patch in the middle, with Mercury inside the Sun. So everything moves
/// outwards by the same step, and the empty part after Neptune is shortened.
double displayOrbitRadius(double distance) {
  const step = 6.0;
  const plutoGap = 8.0;
  if (distance <= _neptuneDistance) return distance + step;
  return _neptuneDistance + step + (distance - _neptuneDistance) * plutoGap / (_plutoDistance - _neptuneDistance);
}

/// How big a planet of [size] is drawn, in display units. The square root lets
/// Mercury and Pluto stay visible beside Jupiter, in the right order of size.
double displayBodyRadius(double size) => 1.9 * math.sqrt(size);

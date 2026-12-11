import 'dart:ui' show Color;

class Moon {
  final String name;
  final double size;
  final double distance;
  final String texture;

  const Moon({required this.name, required this.size, required this.distance, required this.texture});
}

class Planet {
  final String name;

  /// In relation to Earth, but not to scale: see `displayBodyRadius`.
  final double size;

  /// Only used for drawing. The real distance is [distanceFromSunKm].
  final double distanceFromSun;
  final String distanceFromSunKm;

  /// In Earth days.
  final double orbitalPeriod;

  /// In kilometers, from the mean radius.
  final int diameter;

  /// In °C: at the surface, or at a pressure of 1 bar on a planet without one.
  final int averageTemp;

  /// False for the gas and ice giants.
  final bool hasSurface;

  /// Radians per second around the planet's own axis. Negative for planets that
  /// spin backwards. Ordered like the real days, but not to scale.
  final double rotationSpeed;

  /// Radians per second around the Sun. Not to scale either.
  final double orbitSpeed;

  /// How far the axis leans, 0 to 90. A planet that is upside down has a small
  /// tilt and a negative [rotationSpeed] here, which looks the same.
  final double axialTiltDegrees;

  /// Where the planet starts on its orbit. Fixed, so every platform and every
  /// visit shows the same sky. Not an astronomical position.
  final double startAngleDegrees;
  final String texture;

  /// Radial strip of the rings, from the inner to the outer edge.
  final String? ringTexture;

  /// Drawn until [texture] has arrived, or when it can't be loaded.
  final Color color;
  final String description;
  final List<String> funFacts;
  final List<Moon> moons;
  final String wikipediaUrl;

  const Planet({
    required this.name,
    required this.size,
    required this.distanceFromSun,
    required this.distanceFromSunKm,
    required this.orbitalPeriod,
    required this.diameter,
    required this.averageTemp,
    required this.rotationSpeed,
    required this.orbitSpeed,
    required this.startAngleDegrees,
    required this.texture,
    required this.description,
    required this.funFacts,
    required this.wikipediaUrl,
    this.hasSurface = true,
    this.moons = const [],
    this.axialTiltDegrees = 0,
    this.ringTexture,
    this.color = const Color(0xFF9E9E9E),
  });
}

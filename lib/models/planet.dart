class Moon {
  final String name;
  final double size;
  final double distance;
  final String texture;

  const Moon({required this.name, required this.size, required this.distance, required this.texture});
}

class Planet {
  final String name;
  final double size;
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
  final double rotationSpeed;
  final double orbitSpeed;

  /// Where the planet starts on its orbit. Fixed, so every platform and every
  /// visit shows the same sky. Not an astronomical position.
  final double startAngleDegrees;
  final String texture;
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
  });
}

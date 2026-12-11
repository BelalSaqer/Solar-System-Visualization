import 'dart:async';

import '../models/historical_event.dart';
import '../models/planet.dart';
import '../scene/orbits.dart';
import '../services/preferences_store.dart';
import 'controller.dart';

/// Asks the camera to fly to a planet, or to the whole system when [planetName]
/// is null. Every request is a new object, so the same planet can be asked for twice.
class CameraRequest {
  final String? planetName;

  CameraRequest(this.planetName);
}

/// Which planet and timeline event are selected, and whether the planets move.
class HomeController extends Controller {
  final List<Planet> planets;
  final PreferencesStore _preferences;

  HomeController({required this.planets, required this._preferences})
    : _selectedPlanet = findPlanetByName('Earth', planets) ?? planets.first;

  Planet _selectedPlanet;
  Planet get selectedPlanet => _selectedPlanet;

  HistoricalEvent? _selectedEvent;
  HistoricalEvent? get selectedEvent => _selectedEvent;

  bool _orbiting = true;
  bool get orbiting => _orbiting;

  CameraRequest _cameraRequest = CameraRequest(null);
  CameraRequest get cameraRequest => _cameraRequest;

  bool _userHasSelected = false;

  /// Selects the planet from the last visit, unless the user was faster.
  Future<void> restoreLastPlanet() async {
    final planet = findPlanetByName(await attempt(_preferences.loadLastPlanet), planets);
    if (planet == null || _userHasSelected) return;
    _selectedPlanet = planet;
    notifyListeners();
  }

  void selectPlanet(Planet planet) {
    _select(planet);
    notifyListeners();
  }

  void selectEvent(HistoricalEvent event) {
    _selectedEvent = event;
    final planet = findPlanetByName(event.relatedPlanet, planets);
    if (planet == null) {
      _cameraRequest = CameraRequest(null);
    } else {
      _select(planet);
    }
    notifyListeners();
  }

  void pause() {
    if (!_orbiting) return;
    _orbiting = false;
    notifyListeners();
  }

  void toggleOrbiting() {
    _orbiting = !_orbiting;
    notifyListeners();
  }

  void _select(Planet planet) {
    _userHasSelected = true;
    _selectedPlanet = planet;
    _cameraRequest = CameraRequest(planet.name);
    unawaited(attempt(() => _preferences.saveLastPlanet(planet.name)));
  }
}

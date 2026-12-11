import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/data/planets_data.dart';
import 'package:solar_system_flutter/data/timeline_data.dart';
import 'package:solar_system_flutter/models/planet.dart';
import 'package:solar_system_flutter/state/home_controller.dart';

import '../support/fakes.dart';

void main() {
  Planet planet(String name) => planets.firstWhere((p) => p.name == name);

  HomeController controller([FakePreferences? preferences]) {
    final result = HomeController(planets: planets, preferences: preferences ?? FakePreferences());
    addTearDown(result.dispose);
    return result;
  }

  test('starts on Earth, moving, with the whole system in view', () {
    final home = controller();
    expect(home.selectedPlanet.name, 'Earth');
    expect(home.orbiting, isTrue);
    expect(home.cameraRequest.planetName, isNull);
  });

  test('restores the planet from the last visit without moving the camera', () async {
    final home = controller(FakePreferences(lastPlanet: 'Saturn'));
    await home.restoreLastPlanet();
    expect(home.selectedPlanet.name, 'Saturn');
    expect(home.cameraRequest.planetName, isNull);
  });

  test('a slow restore does not undo what the user tapped meanwhile', () async {
    final preferences = FakePreferences(lastPlanet: 'Saturn')..lastPlanetGate = Completer();
    final home = controller(preferences);
    final restoring = home.restoreLastPlanet();

    home.selectPlanet(planet('Mars'));
    preferences.lastPlanetGate!.complete();
    await restoring;

    expect(home.selectedPlanet.name, 'Mars');
  });

  test('ignores a stored planet that no longer exists, and broken storage', () async {
    final home = controller(FakePreferences(lastPlanet: 'Vulcan'));
    await home.restoreLastPlanet();
    expect(home.selectedPlanet.name, 'Earth');

    final broken = controller(FakePreferences()..broken = true);
    await broken.restoreLastPlanet();
    broken.selectPlanet(planet('Mars'));
    await pumpEventQueue();
    expect(broken.selectedPlanet.name, 'Mars');
  });

  test('selecting a planet saves it and asks the camera to fly there, every time', () async {
    final preferences = FakePreferences();
    final home = controller(preferences);

    home.selectPlanet(planet('Mars'));
    final first = home.cameraRequest;
    home.selectPlanet(planet('Mars'));
    await pumpEventQueue();

    expect(preferences.lastPlanet, 'Mars');
    expect(home.cameraRequest.planetName, 'Mars');
    expect(home.cameraRequest, isNot(same(first)));
  });

  test('an event about a planet selects it; a general one returns to the overview', () {
    final home = controller();

    home.selectEvent(historicalEvents.firstWhere((e) => e.relatedPlanet == 'Uranus'));
    expect(home.selectedPlanet.name, 'Uranus');
    expect(home.cameraRequest.planetName, 'Uranus');

    final general = historicalEvents.firstWhere((e) => e.relatedPlanet == null);
    home.selectEvent(general);
    expect(home.selectedEvent, general);
    expect(home.selectedPlanet.name, 'Uranus');
    expect(home.cameraRequest.planetName, isNull);
  });

  test('pauses and plays', () {
    final home = controller();
    var notified = 0;
    home.addListener(() => notified++);
    home.toggleOrbiting();
    expect(home.orbiting, isFalse);
    home.toggleOrbiting();
    expect(home.orbiting, isTrue);
    expect(notified, 2);
  });
}

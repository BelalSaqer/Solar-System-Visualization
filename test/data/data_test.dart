import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/data/planets_data.dart';
import 'package:solar_system_flutter/data/quiz_data.dart';
import 'package:solar_system_flutter/data/timeline_data.dart';

void main() {
  final names = [for (final planet in planets) planet.name];

  group('planets', () {
    test('are the eight planets and Pluto, from the Sun outwards', () {
      expect(names, ['Mercury', 'Venus', 'Earth', 'Mars', 'Jupiter', 'Saturn', 'Uranus', 'Neptune', 'Pluto']);
      for (final (index, planet) in planets.indexed.skip(1)) {
        expect(planet.distanceFromSun, greaterThan(planets[index - 1].distanceFromSun));
        expect(planet.orbitalPeriod, greaterThan(planets[index - 1].orbitalPeriod));
      }
    });

    test('have a description, three facts and a page to read more', () {
      for (final planet in planets) {
        expect(planet.description, isNotEmpty);
        expect(planet.funFacts.toSet(), hasLength(3), reason: planet.name);
        expect(planet.wikipediaUrl, startsWith('https://en.wikipedia.org/wiki/'));
      }
    });

    // The values and their sources are in docs/FACTS.md.
    test('have the diameters and years of the JPL tables', () {
      expect(
        {for (final planet in planets) planet.name: planet.diameter},
        {
          'Mercury': 4879,
          'Venus': 12104,
          'Earth': 12742,
          'Mars': 6779,
          'Jupiter': 139822,
          'Saturn': 116464,
          'Uranus': 50724,
          'Neptune': 49244,
          'Pluto': 2377,
        },
      );
      expect(
        [for (final planet in planets) planet.orbitalPeriod],
        [88, 225, 365.25, 687, 4333, 10756, 30687, 60190, 90553],
      );
    });

    test('only the giants have no surface', () {
      expect(planets.where((planet) => !planet.hasSurface).map((planet) => planet.name), [
        'Jupiter',
        'Saturn',
        'Uranus',
        'Neptune',
      ]);
    });

    test('every texture exists', () {
      final textures = {
        sunTexture,
        saturnRingTexture,
        ...asteroidTextures,
        for (final planet in planets) ...[planet.texture, for (final moon in planet.moons) moon.texture],
      };
      for (final texture in textures) {
        expect(File(texture).existsSync(), isTrue, reason: texture);
      }
    });
  });

  group('quiz', () {
    test('has ten different questions', () {
      expect(quizQuestions.map((question) => question.question).toSet(), hasLength(10));
    });

    test('offers four different answers, and the right one is among them', () {
      for (final question in quizQuestions) {
        expect(question.options.toSet(), hasLength(4), reason: question.question);
        expect(question.options, hasLength(4), reason: question.question);
        expect(question.options, contains(question.correctAnswer), reason: question.question);
        expect(names, containsAll(question.options), reason: question.question);
      }
    });
  });

  group('timeline', () {
    test('has thirteen events in order', () {
      expect(historicalEvents, hasLength(13));
      final years = [for (final event in historicalEvents) int.parse(event.date)];
      expect(years, [...years]..sort());
    });

    test('only names planets that exist', () {
      for (final event in historicalEvents) {
        expect([null, ...names], contains(event.relatedPlanet), reason: event.title);
        expect(event.wikipediaUrl, startsWith('https://en.wikipedia.org/wiki/'));
      }
    });
  });

  test('the texts use American spelling', () {
    final british = RegExp(r'\w*(colour|centre|metre|neighbour|harbour|grey|organis|recognis|revolutionis)\w*');
    for (final file in ['planets_data', 'quiz_data', 'timeline_data']) {
      final text = File('lib/data/$file.dart').readAsStringSync();
      final found = british.allMatches(text).map((match) => match[0]);
      expect(found, isEmpty, reason: file);
    }
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/data/content_ar.dart';
import 'package:solar_system_flutter/data/content_en.dart';
import 'package:solar_system_flutter/data/planets_data.dart';
import 'package:solar_system_flutter/data/quiz_data.dart';
import 'package:solar_system_flutter/data/timeline_data.dart';
import 'package:solar_system_flutter/scene/missions.dart';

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
        [for (final planet in planets) planet.distanceFromSunKm / 1000000],
        [57.9, 108.2, 149.6, 228, 778.5, 1400, 2900, 4500, 5900],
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
      expect(quizQuestions.map((question) => question.id).toSet(), hasLength(10));
    });

    test('offers four different answers, and the right one is among them', () {
      for (final question in quizQuestions) {
        expect(question.options.toSet(), hasLength(4), reason: question.id);
        expect(question.options, hasLength(4), reason: question.id);
        expect(question.options, contains(question.correctAnswer), reason: question.id);
        expect(names, containsAll(question.options), reason: question.id);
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
        expect([null, ...names], contains(event.relatedPlanet), reason: event.id);
      }
    });
  });

  for (final (language, content) in const [('en', contentEn), ('ar', contentAr)]) {
    test('every planet, question, event and spacecraft has its texts in "$language"', () {
      expect(content.planets.keys, names);
      expect(content.questions.keys, quizQuestions.map((question) => question.id));
      expect(content.events.keys, historicalEvents.map((event) => event.id));
      expect(content.missions.keys, spaceMissions.map((mission) => mission.name));
      for (final planet in content.planets.values) {
        expect(planet.funFacts.toSet(), hasLength(3), reason: planet.name);
      }
      expect({for (final planet in content.planets.values) planet.name}, hasLength(planets.length));
      expect(content.questions.values.toSet(), hasLength(quizQuestions.length));
      expect(content.months.toSet(), hasLength(12));

      final pages = [
        for (final planet in content.planets.values) planet.wikipediaUrl,
        for (final event in content.events.values) event.wikipediaUrl,
      ];
      expect(pages.toSet(), hasLength(22));
      expect(pages, everyElement(startsWith('https://$language.wikipedia.org/wiki/')));
    });
  }

  group('the Arabic texts', () {
    /// Each text in English and in Arabic.
    final pairs = [
      for (final name in names) ...[
        (contentEn.planets[name]!.description, contentAr.planets[name]!.description),
        for (var i = 0; i < 3; i++) (contentEn.planets[name]!.funFacts[i], contentAr.planets[name]!.funFacts[i]),
      ],
      for (final id in contentEn.questions.keys) (contentEn.questions[id]!, contentAr.questions[id]!),
      for (final id in contentEn.events.keys) ...[
        (contentEn.events[id]!.title, contentAr.events[id]!.title),
        (contentEn.events[id]!.description, contentAr.events[id]!.description),
      ],
      for (final name in contentEn.missions.keys) (contentEn.missions[name]!, contentAr.missions[name]!),
    ];

    test('have the same numbers as the English ones', () {
      List<String> numbers(String text) => [
        for (final match in RegExp(r'\d+(?:[.,]\d+)*%?').allMatches(text)) match[0]!,
      ];
      for (final (english, arabic) in pairs) {
        expect(numbers(arabic), numbers(english), reason: english);
      }
    });

    test('have no Latin letters, no other digits, and tanween before the alif', () {
      for (final (_, arabic) in pairs) {
        expect(arabic, isNot(matches(RegExp('[A-Za-z\u0660-\u0669]|\u0627\u064B'))));
      }
    });

    test('call Pluto a dwarf planet where the English does', () {
      for (final (english, arabic) in pairs) {
        expect(arabic.contains('قزم'), english.contains('dwarf planet'), reason: english);
      }
    });
  });

  test('the texts use American spelling', () {
    final british = RegExp(r'\w*(colour|centre|metre|neighbour|harbour|grey|organis|recognis|revolutionis)\w*');
    final text = File('lib/data/content_en.dart').readAsStringSync();
    expect(british.allMatches(text).map((match) => match[0]), isEmpty);
  });
}

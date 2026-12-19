import '../models/app_content.dart';

// The source of every fact is in docs/FACTS.md. content_ar.dart says the same in
// Arabic: change both together.

const AppContent contentEn = AppContent(
  planets: {
    'Mercury': PlanetText(
      name: 'Mercury',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Mercury_(planet)',
      description: 'Mercury is the smallest and innermost planet in the Solar System. Its orbit around the Sun takes only 88 Earth days, making it the fastest planet.',
      funFacts: [
        'Mercury has no moons and almost no atmosphere',
        'Mercury is the closest planet to the Sun, but Venus is hotter',
        "Mercury's surface resembles our Moon's heavily cratered terrain",
      ],
    ),
    'Venus': PlanetText(
      name: 'Venus',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Venus',
      description: "Venus is the second planet from the Sun and the one that comes closest to Earth. It's one of the four rocky inner planets.",
      funFacts: [
        'Venus spins the opposite way to most other planets',
        "It's the hottest planet in the solar system",
        'Venus takes 243 Earth days to spin once, which is longer than its year',
      ],
    ),
    'Earth': PlanetText(
      name: 'Earth',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Earth',
      description: 'Earth is the third planet from the Sun and the only place known to harbor life. Water covers about 71% of its surface.',
      funFacts: [
        'Earth is the only planet whose English name does not come from Greek or Roman mythology',
        "Earth's inner core is about as hot as the surface of the Sun",
        "Earth's outermost layer of air reaches about 10,000 kilometers into space",
      ],
    ),
    'Mars': PlanetText(
      name: 'Mars',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Mars',
      description: "Mars is the fourth planet from the Sun and is often called the 'Red Planet' due to its reddish appearance in the night sky.",
      funFacts: [
        'Mars has the largest volcano in the solar system, Olympus Mons',
        'The red color comes from iron oxide (rust) on its surface',
        'Mars has two moons: Phobos and Deimos',
      ],
    ),
    'Jupiter': PlanetText(
      name: 'Jupiter',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Jupiter',
      description: "Jupiter is the largest planet in the solar system. It's a gas giant, and its Great Red Spot is a storm bigger than Earth.",
      funFacts: [
        'Jupiter has the shortest day of any planet, about 10 hours',
        'Astronomers have followed the Great Red Spot since at least 1831',
        'Jupiter has 115 known moons (as of 2026)',
      ],
    ),
    'Saturn': PlanetText(
      name: 'Saturn',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Saturn',
      description: 'Saturn is the sixth planet from the Sun and is famous for its prominent ring system, made of countless pieces of ice, rock, and dust.',
      funFacts: [
        "Saturn's rings are mostly made of water ice",
        'Saturn has 293 known moons (as of 2026), more than any other planet',
        'Saturn is the only planet that is less dense than water',
      ],
    ),
    'Uranus': PlanetText(
      name: 'Uranus',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Uranus',
      description:
          "Uranus is the seventh planet from the Sun. It's an ice giant and the only planet that spins on its side.",
      funFacts: [
        'Uranus and Venus spin the opposite way to the other planets',
        'It has 13 known rings',
        'The planet is named after the Greek god of the sky',
      ],
    ),
    'Neptune': PlanetText(
      name: 'Neptune',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Neptune',
      description: "Neptune is the eighth and farthest planet from the Sun. It's an ice giant, and methane in its atmosphere helps to give it its blue color.",
      funFacts: [
        'Neptune has the strongest winds in the solar system',
        'The Great Dark Spot, a storm the size of Earth seen in 1989, has since disappeared',
        'Neptune takes about 165 Earth years to orbit the Sun',
      ],
    ),
    'Pluto': PlanetText(
      name: 'Pluto',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Pluto',
      description: 'Pluto is a dwarf planet in the Kuiper belt. It was considered the ninth planet until it was reclassified as a dwarf planet in 2006.',
      funFacts: [
        "Pluto is smaller than Earth's Moon",
        'It has five known moons, and Charon is the largest',
        'A year on Pluto lasts about 248 Earth years',
      ],
    ),
  },
  questions: {
    'redPlanet': 'Which planet is known as the Red Planet?',
    'largest': 'What is the largest planet in our solar system?',
    'closest': 'Which planet is closest to the Sun?',
    'mostMoons': 'Which planet has the most moons?',
    'brightestRings': 'Which planet has the biggest and brightest rings?',
    'hottest': 'What is the hottest planet in our solar system?',
    'onItsSide': 'Which planet spins on its side?',
    'clockwise': "Which of these planets spins clockwise, seen from above the Sun's north pole?",
    'greatRedSpot': 'Which planet has a Great Red Spot?',
    'earthsTwin': "Which planet is called Earth's twin because of its similar size?",
  },
  events: {
    'heliocentrism': EventText(
      title: 'Heliocentric Theory',
      description:
          'Nicolaus Copernicus publishes his heliocentric theory, placing the Sun at the center of the universe.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Heliocentrism',
    ),
    'galileo': EventText(
      title: "Galileo's Observations",
      description: "Galileo Galilei discovers Jupiter's four largest moons using his telescope.",
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Galileo_Galilei',
    ),
    'newton': EventText(
      title: "Newton's Laws",
      description: 'Isaac Newton publishes Principia, explaining universal gravitation and laws of motion.',
      wikipediaUrl: "https://en.wikipedia.org/wiki/Newton's_laws_of_motion",
    ),
    'uranus': EventText(
      title: 'Discovery of Uranus',
      description: 'William Herschel discovers Uranus, the first planet found using a telescope.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/William_Herschel',
    ),
    'neptune': EventText(
      title: 'Discovery of Neptune',
      description: 'Johann Galle finds Neptune close to where Urbain Le Verrier had calculated it would be.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Discovery_of_Neptune',
    ),
    'sputnik': EventText(
      title: 'Sputnik 1',
      description: 'The Soviet Union launches the first artificial satellite into orbit around Earth.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Sputnik_1',
    ),
    'gagarin': EventText(
      title: 'First Human in Space',
      description: 'Yuri Gagarin becomes the first human to orbit Earth.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Vostok_1',
    ),
    'moonLanding': EventText(
      title: 'Moon Landing',
      description: 'Apollo 11 lands humans on the Moon for the first time.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Apollo_11',
    ),
    'voyager': EventText(
      title: 'Voyager Missions',
      description:
          'Voyager 1 and 2 are launched. They later become the first human-made objects in interstellar space.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Voyager_program',
    ),
    'hubble': EventText(
      title: 'Hubble Launch',
      description:
          'The Hubble Space Telescope is launched. It sees far more detail than telescopes below the atmosphere.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Hubble_Space_Telescope',
    ),
    'plutoReclassified': EventText(
      title: "Pluto's Reclassification",
      description: 'Pluto is reclassified as a dwarf planet by the International Astronomical Union.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/IAU_definition_of_planet',
    ),
    'plutoFlyby': EventText(
      title: 'Pluto Flyby',
      description: "NASA's New Horizons becomes the first spacecraft to fly past Pluto.",
      wikipediaUrl: 'https://en.wikipedia.org/wiki/New_Horizons',
    ),
    'blackHole': EventText(
      title: 'First Black Hole Image',
      description: 'The Event Horizon Telescope team publishes the first image of a black hole, observed in 2017.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Event_Horizon_Telescope',
    ),
  },
  months: [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ],
  missions: {'Voyager 1': 'Voyager 1', 'New Horizons': 'New Horizons'},
);

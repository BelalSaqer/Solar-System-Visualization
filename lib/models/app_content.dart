/// The texts about planets, quiz and timeline in one language. Everything is
/// found by a key that is the same in every language: the planet's English name,
/// or the id of the question or event.
class AppContent {
  final Map<String, PlanetText> planets;

  /// The quiz questions. Their answers are planets.
  final Map<String, String> questions;
  final Map<String, EventText> events;

  /// The names of the spacecraft in the solar system.
  final Map<String, String> missions;

  /// January to December.
  final List<String> months;

  /// The entry of assets/apod/saved.json. Null in its own language, English.
  final SavedPictureText? savedPicture;

  const AppContent({
    required this.planets,
    required this.questions,
    required this.events,
    required this.missions,
    required this.months,
    this.savedPicture,
  });

  String planetName(String planet) => planets[planet]!.name;
}

class PlanetText {
  final String name;
  final String description;
  final List<String> funFacts;
  final String wikipediaUrl;

  const PlanetText({required this.name, required this.description, required this.funFacts, required this.wikipediaUrl});
}

class SavedPictureText {
  final String title;
  final String explanation;

  /// For people who can't see the picture.
  final String alt;

  const SavedPictureText({required this.title, required this.explanation, required this.alt});
}

class EventText {
  final String title;
  final String description;
  final String wikipediaUrl;

  const EventText({required this.title, required this.description, required this.wikipediaUrl});
}

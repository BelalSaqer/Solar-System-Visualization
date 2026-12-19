import 'package:shared_preferences/shared_preferences.dart';

/// What the app remembers between visits.
abstract interface class PreferencesStore {
  Future<int?> loadBestScore();

  /// Keeps [score] if it beats the stored best, and returns the best.
  Future<int> recordScore(int score);

  Future<String?> loadLastPlanet();

  Future<void> saveLastPlanet(String planetName);

  /// As in `AppLanguage.code`. Null until someone chooses a language.
  Future<String?> loadLanguage();

  Future<void> saveLanguage(String code);
}

class DevicePreferencesStore implements PreferencesStore {
  // Changing these names would lose what current visitors have stored.
  static const _bestScoreKey = 'best_quiz_score';
  static const _lastPlanetKey = 'last_selected_planet';
  // web/index.html reads this one too.
  static const _languageKey = 'language';

  @override
  Future<int?> loadBestScore() async => (await SharedPreferences.getInstance()).getInt(_bestScoreKey);

  @override
  Future<int> recordScore(int score) async {
    final preferences = await SharedPreferences.getInstance();
    final best = preferences.getInt(_bestScoreKey);
    if (best != null && best >= score) return best;
    await preferences.setInt(_bestScoreKey, score);
    return score;
  }

  @override
  Future<String?> loadLastPlanet() async => (await SharedPreferences.getInstance()).getString(_lastPlanetKey);

  @override
  Future<void> saveLastPlanet(String planetName) async {
    await (await SharedPreferences.getInstance()).setString(_lastPlanetKey, planetName);
  }

  @override
  Future<String?> loadLanguage() async => (await SharedPreferences.getInstance()).getString(_languageKey);

  @override
  Future<void> saveLanguage(String code) async {
    await (await SharedPreferences.getInstance()).setString(_languageKey, code);
  }
}

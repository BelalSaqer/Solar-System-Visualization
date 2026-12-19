import 'package:flutter/foundation.dart';

import '../models/app_language.dart';
import '../services/preferences_store.dart';
import 'controller.dart';

/// The language the app is shown in; a choice is remembered on this device.
class LanguageController extends Controller {
  final PreferencesStore _preferences;

  /// Loads what a language needs. The app never shows a language before that.
  final Future<void> Function(AppLanguage language) _prepare;

  /// Forgets a language that the address asked for only for this visit.
  final VoidCallback _endVisit;

  LanguageController(this._current, {required this._preferences, required this._prepare, required this._endVisit});

  /// Opens in the language of [startLanguage], or in English if that one can't be loaded.
  static Future<LanguageController> open({
    String? address,
    String? visit,
    required String device,
    required PreferencesStore preferences,
    required Future<void> Function(AppLanguage language) prepare,
    required VoidCallback endVisit,
  }) async {
    String? saved;
    try {
      saved = await preferences.loadLanguage();
    } on Object catch (error) {
      debugPrint('Preferences are unavailable: $error');
    }
    var language = startLanguage(address: address, visit: visit, saved: saved, device: device);
    try {
      await prepare(language);
    } on Object catch (error) {
      debugPrint('${language.code} could not be loaded: $error');
      language = AppLanguage.english;
    }
    return LanguageController(language, preferences: preferences, prepare: prepare, endVisit: endVisit);
  }

  AppLanguage _current;
  AppLanguage get current => _current;

  int _choices = 0;

  /// Switches to [language]. Returns false, and changes nothing, if it can't be
  /// loaded. Of several choices while loading, the last one counts.
  Future<bool> choose(AppLanguage language) async {
    final choice = ++_choices;
    try {
      await _prepare(language);
    } on Object catch (error) {
      debugPrint('${language.code} could not be loaded: $error');
      return choice != _choices;
    }
    if (choice != _choices) return true;
    _current = language;
    notifyListeners();
    _endVisit();
    await attempt<void>(() => _preferences.saveLanguage(language.code));
    return true;
  }
}

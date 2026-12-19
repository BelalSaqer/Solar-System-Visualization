import '../models/apod_entry.dart';
import '../models/apod_translation.dart';
import '../models/app_message.dart';
import '../services/apod_service.dart';
import '../services/service_exception.dart';
import '../services/translation_service.dart';
import 'controller.dart';

sealed class ApodState {
  const ApodState();
}

class ApodLoading extends ApodState {
  const ApodLoading();
}

class ApodLoaded extends ApodState {
  final ApodEntry entry;

  const ApodLoaded(this.entry);
}

/// NASA can't be reached, so an entry that comes with the app is shown.
class ApodSaved extends ApodState {
  final ApodEntry entry;

  /// Whether NASA is being asked again.
  final bool retrying;

  const ApodSaved(this.entry, {this.retrying = false});
}

/// Neither NASA's entry nor the saved one is available.
class ApodFailed extends ApodState {
  final AppMessage message;

  const ApodFailed(this.message);
}

/// NASA's picture of the day. Nothing is fetched until [open] is called.
class ApodController extends Controller {
  final ApodService _service;
  final ApodService _saved;
  final TranslationService _translations;
  final DateTime Function() _now;

  ApodController(this._service, {required this._saved, required this._translations, this._now = DateTime.now});

  ApodState _state = const ApodLoading();
  ApodState get state => _state;

  bool _fetching = false;
  DateTime? _loadedAt;

  ApodTranslation? _translation;
  bool _translationShown = false;

  /// What to show instead of the live entry's title and explanation, or null for NASA's own text.
  ApodTranslation? get translation => _translationShown ? _translation : null;

  bool _translating = false;
  bool get translating => _translating;

  /// Why the last attempt to translate failed.
  AppMessage? _translationProblem;
  AppMessage? get translationProblem => _translationProblem;

  /// Called when the panel is shown. Fetches again after a failure, and when there
  /// may be a newer picture: NASA changes it at midnight in Washington, so in Europe
  /// or Asia the day can be hours old before its picture is there.
  void open() {
    _translationProblem = null;
    if (_state case ApodLoaded(:final entry)) {
      final now = _now();
      final isTodays = !entry.date.isBefore(DateTime(now.year, now.month, now.day));
      final checkedRecently = now.difference(_loadedAt!) < const Duration(hours: 1);
      if (isTodays || checkedRecently) return;
    }
    retry();
  }

  Future<void> retry() async {
    if (_fetching) return;
    _fetching = true;
    // A picture already loaded stays on screen while a newer one is looked for.
    final shown = _state;
    _state = switch (shown) {
      ApodLoaded() => shown,
      ApodSaved(:final entry) => ApodSaved(entry, retrying: true),
      _ => const ApodLoading(),
    };
    notifyListeners();
    try {
      final entry = await _service.fetchLatest();
      if (shown is! ApodLoaded || shown.entry.date != entry.date) _forgetTranslation();
      _state = ApodLoaded(entry);
      _loadedAt = _now();
    } on ServiceException catch (error) {
      if (shown is ApodLoaded) {
        // Keep the live picture, and look again an hour later.
        _state = shown;
        _loadedAt = _now();
      } else {
        _state = await _savedOr(ApodFailed(error.message));
      }
    } finally {
      _fetching = false;
      notifyListeners();
    }
  }

  /// Switches the live entry between NASA's text and its translation, which is
  /// asked for the first time only.
  Future<void> toggleTranslation() async {
    final state = _state;
    if (state is! ApodLoaded || _translating) return;
    if (_translation != null) {
      _translationShown = !_translationShown;
      notifyListeners();
      return;
    }
    _translating = true;
    _translationProblem = null;
    notifyListeners();
    final date = state.entry.date;
    ApodTranslation? translation;
    AppMessage? problem;
    try {
      translation = await _translations.translateApod(date);
    } on ServiceException catch (error) {
      problem = error.message;
    }
    // Meanwhile there may be a newer picture, with its own translation.
    if (_state case ApodLoaded(:final entry) when entry.date == date) {
      _translating = false;
      _translation = translation;
      _translationShown = translation != null;
      _translationProblem = problem;
      notifyListeners();
    }
  }

  void _forgetTranslation() {
    _translation = null;
    _translationShown = false;
    _translating = false;
    _translationProblem = null;
  }

  Future<ApodState> _savedOr(ApodFailed failure) async {
    try {
      return ApodSaved(await _saved.fetchLatest());
    } on ServiceException {
      return failure;
    }
  }
}

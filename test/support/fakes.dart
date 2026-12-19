import 'dart:async';

import 'package:solar_system_flutter/models/apod_entry.dart';
import 'package:solar_system_flutter/models/apod_translation.dart';
import 'package:solar_system_flutter/models/app_message.dart';
import 'package:solar_system_flutter/models/chat_turn.dart';
import 'package:solar_system_flutter/services/apod_service.dart';
import 'package:solar_system_flutter/services/chat_service.dart';
import 'package:solar_system_flutter/services/preferences_store.dart';
import 'package:solar_system_flutter/services/service_exception.dart';
import 'package:solar_system_flutter/services/translation_service.dart';

import 'texts.dart';

class FakePreferences implements PreferencesStore {
  int? bestScore;
  String? lastPlanet;
  String? language;

  /// Set to make every call fail.
  bool broken = false;

  /// Set to hold back [loadLastPlanet] until it completes.
  Completer<void>? lastPlanetGate;

  FakePreferences({this.bestScore, this.lastPlanet, this.language});

  void _check() {
    if (broken) throw StateError('storage is blocked');
  }

  @override
  Future<int?> loadBestScore() async {
    _check();
    return bestScore;
  }

  @override
  Future<int> recordScore(int score) async {
    _check();
    if (score > (bestScore ?? -1)) bestScore = score;
    return bestScore!;
  }

  @override
  Future<String?> loadLastPlanet() async {
    final stored = lastPlanet;
    await lastPlanetGate?.future;
    _check();
    return stored;
  }

  @override
  Future<void> saveLastPlanet(String planetName) async {
    _check();
    lastPlanet = planetName;
  }

  @override
  Future<String?> loadLanguage() async {
    _check();
    return language;
  }

  @override
  Future<void> saveLanguage(String code) async {
    _check();
    language = code;
  }
}

/// Answers each message with what [onSend] returns or throws.
class FakeChatService implements ChatService {
  FutureOr<String> Function(String message) onSend;

  final List<({String message, List<ChatTurn> history, String? selectedPlanet, String? language})> requests = [];

  FakeChatService([this.onSend = _echo]);

  static String _echo(String message) => 'Answer to: $message';

  @override
  Future<String> send({
    required String message,
    required List<ChatTurn> history,
    String? selectedPlanet,
    String? language,
  }) async {
    requests.add((message: message, history: [...history], selectedPlanet: selectedPlanet, language: language));
    return onSend(message);
  }
}

/// Returns what [onFetch] returns or throws.
class FakeApodService implements ApodService {
  FutureOr<ApodEntry> Function() onFetch;
  int fetches = 0;

  FakeApodService(this.onFetch);

  FakeApodService.failing([String message = 'NASA is down.'])
    : onFetch = (() => throw ServiceException(saying(message)));

  @override
  Future<ApodEntry> fetchLatest() async {
    fetches++;
    return onFetch();
  }
}

/// Answers each date with what [onTranslate] returns or throws.
class FakeTranslationService implements TranslationService {
  FutureOr<ApodTranslation> Function() onTranslate;
  final List<DateTime> dates = [];

  FakeTranslationService(this.onTranslate);

  FakeTranslationService.failing()
    : onTranslate = (() => throw const ServiceException(AppMessage(MessageCode.translationUnavailable)));

  @override
  Future<ApodTranslation> translateApod(DateTime date) async {
    dates.add(date);
    return onTranslate();
  }
}

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/apod_entry.dart';

class ApodServiceException implements Exception {
  final String message;
  ApodServiceException(this.message);

  @override
  String toString() => message;
}

const nasaDemoKey = 'DEMO_KEY';

/// Resolves the raw `NASA_API_KEY` dart-define into the key to send:
/// blank (not passed, or passed empty) falls back to [nasaDemoKey].
String resolveNasaApiKey(String raw) {
  final key = raw.trim();
  return key.isEmpty ? nasaDemoKey : key;
}

/// Fetches NASA's Astronomy Picture of the Day.
///
/// The API key comes from `--dart-define=NASA_API_KEY=...` at build time
/// (see `scripts/build_web.sh`). Without it, falls back to NASA's public
/// `DEMO_KEY` (30 requests/hour per IP) and [warnIfUsingDemoKey] logs a
/// warning at startup. If the personal key is rejected or rate-limited,
/// retries once with `DEMO_KEY`. The result is cached in memory per calendar
/// day so reopening this panel doesn't re-fetch needlessly.
class ApodService {
  static const _demoKey = nasaDemoKey;
  static final _apiKey = resolveNasaApiKey(const String.fromEnvironment('NASA_API_KEY'));

  static bool get usingDemoKey => _apiKey == _demoKey;

  /// Called once from `main()` so a build missing the key is obvious in the
  /// browser console right away, not only after DEMO_KEY's limit is hit.
  static void warnIfUsingDemoKey() {
    if (!usingDemoKey) return;
    debugPrint(
      '⚠️ WARNING: NASA_API_KEY was not provided at build time — falling back '
      "to NASA's shared DEMO_KEY (30 requests/hour per IP). The Astronomy "
      'Picture of the Day will fail once that limit is hit. Build with '
      'scripts/build_web.sh (or --dart-define=NASA_API_KEY=...).',
    );
  }

  static ApodEntry? _cached;
  static String? _cachedForDate;

  static Future<http.Response> _get(String key) => http
      .get(Uri.https('api.nasa.gov', '/planetary/apod', {'api_key': key}))
      .timeout(const Duration(seconds: 12));

  static Future<ApodEntry> fetch() async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (_cached != null && _cachedForDate == today) {
      return _cached!;
    }

    var response = await _get(_apiKey);
    // NASA's API occasionally returns a one-off 5xx; a single retry clears it.
    if (response.statusCode >= 500) {
      response = await _get(_apiKey);
    }
    if (_apiKey != _demoKey && (response.statusCode == 403 || response.statusCode == 429)) {
      response = await _get(_demoKey);
    }

    if (response.statusCode == 429) {
      throw ApodServiceException('NASA\'s demo API is rate-limited right now — try again in a bit.');
    }
    if (response.statusCode != 200) {
      throw ApodServiceException('Failed to load (HTTP ${response.statusCode}).');
    }

    Map<String, dynamic> json;
    try {
      json = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApodServiceException("NASA's response couldn't be read.");
    }

    final entry = ApodEntry.fromJson(json);
    _cached = entry;
    _cachedForDate = today;
    return entry;
  }
}

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/apod_entry.dart';
import '../models/app_message.dart';
import 'service_exception.dart';

abstract interface class ApodService {
  /// Returns the latest entry, or throws a [ServiceException].
  Future<ApodEntry> fetchLatest();
}

/// Reads NASA's public list of entries, newest first. It needs no key and can be
/// called from a browser.
class NasaApodService implements ApodService {
  /// `_fields` leaves out a copy of the whole web page that NASA sends otherwise.
  static final _latest = Uri.https('science.nasa.gov', '/wp-json/wp/v2/apod-basic', {
    'per_page': '1',
    '_fields': 'date,title,explanation,alt,credit,copyright,media_type,hdurl,permalink,url',
  });
  static const _timeout = Duration(seconds: 12);

  final http.Client _client;

  NasaApodService(this._client);

  @override
  Future<ApodEntry> fetchLatest() async {
    final response = await _getWithRetry();
    if (response.statusCode == 429) {
      throw const ServiceException(AppMessage(MessageCode.nasaBusy));
    }
    if (response.statusCode >= 500) {
      throw const ServiceException(AppMessage(MessageCode.nasaProblem));
    }
    if (response.statusCode != 200) {
      throw ServiceException(AppMessage(MessageCode.nasaRefused, value: '${response.statusCode}'));
    }
    return _parse(response.bodyBytes);
  }

  /// A dropped connection or a server error is often gone a moment later, so each
  /// gets a second try. A timeout doesn't: the user has waited long enough.
  Future<http.Response> _getWithRetry() async {
    try {
      final response = await _get();
      if (response.statusCode < 500) return response;
    } on TimeoutException {
      throw _timedOut;
    } on Exception {
      // Tried again below.
    }
    try {
      return await _get();
    } on TimeoutException {
      throw _timedOut;
    } on Exception {
      throw const ServiceException(AppMessage(MessageCode.nasaUnreachable));
    }
  }

  static const _timedOut = ServiceException(AppMessage(MessageCode.nasaTimeout));

  Future<http.Response> _get() => _client.get(_latest).timeout(_timeout);

  static ApodEntry _parse(List<int> body) {
    const unreadable = ServiceException(AppMessage(MessageCode.nasaUnreadable));
    try {
      return switch (jsonDecode(utf8.decode(body))) {
        [final Map<String, Object?> entry, ...] => ApodEntry.fromJson(entry),
        [] => throw const ServiceException(AppMessage(MessageCode.nasaEmpty)),
        _ => throw unreadable,
      };
    } on FormatException {
      throw unreadable;
    }
  }
}

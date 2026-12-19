import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/apod_translation.dart';
import '../models/app_message.dart';
import 'service_exception.dart';
import 'worker_endpoint.dart';

abstract interface class TranslationService {
  /// The Arabic translation of NASA's entry for [date], or a [ServiceException].
  Future<ApodTranslation> translateApod(DateTime date);
}

/// Asks the Cloudflare Worker in `worker/`. Only the date is sent: the Worker gets
/// the text from NASA itself, translates it once and keeps it for everyone.
class WorkerTranslationService implements TranslationService {
  /// Long enough for the Worker to ask NASA, and the model a second time.
  static const _timeout = Duration(seconds: 60);

  static const _unavailable = ServiceException(AppMessage(MessageCode.translationUnavailable));

  final http.Client _client;
  final Uri _endpoint;

  WorkerTranslationService(this._client, {Uri? endpoint})
    : _endpoint = (endpoint ?? workerEndpoint).resolve('translate');

  @override
  Future<ApodTranslation> translateApod(DateTime date) async {
    try {
      final response = await _client
          .post(
            _endpoint,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'date': date.toIso8601String().substring(0, 10)}),
          )
          .timeout(_timeout);
      if (response.statusCode != 200) throw _unavailable;
      return switch (jsonDecode(utf8.decode(response.bodyBytes))) {
        {'title': final String title, 'explanation': final String explanation}
            when title.trim().isNotEmpty && explanation.trim().isNotEmpty =>
          ApodTranslation(title: title, explanation: explanation),
        _ => throw _unavailable,
      };
    } on Exception {
      throw _unavailable;
    }
  }
}

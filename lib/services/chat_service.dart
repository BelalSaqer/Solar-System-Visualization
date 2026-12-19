import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/app_message.dart';
import '../models/chat_turn.dart';
import 'service_exception.dart';

abstract interface class ChatService {
  /// Returns the assistant's reply, or throws a [ServiceException]. [language] is
  /// the app's, for when the language of [message] is unclear.
  Future<String> send({
    required String message,
    required List<ChatTurn> history,
    String? selectedPlanet,
    String? language,
  });
}

/// Talks to the Cloudflare Worker in `worker/`, which runs the model and limits
/// how many messages each visitor can send.
class WorkerChatService implements ChatService {
  static const _defaultEndpoint = String.fromEnvironment(
    'CHAT_ENDPOINT',
    defaultValue: 'https://solar-system-chat.belalsaqer.workers.dev',
  );

  /// Long enough for the Worker to try its main model and then the fallback.
  static const _timeout = Duration(seconds: 45);

  /// The Worker's codes (`ErrorCode` in worker/src/validation.ts) that the app has its own text for.
  static const _codes = {
    'visitor_limit': MessageCode.chatVisitorLimit,
    'visitor_daily_limit': MessageCode.chatVisitorDailyLimit,
    'daily_limit': MessageCode.chatDailyLimit,
    'conversation_too_long': MessageCode.chatTooLong,
    'unavailable': MessageCode.chatProblem,
  };

  final http.Client _client;
  final Uri _endpoint;

  WorkerChatService(this._client, {Uri? endpoint}) : _endpoint = endpoint ?? Uri.parse(_defaultEndpoint);

  @override
  Future<String> send({
    required String message,
    required List<ChatTurn> history,
    String? selectedPlanet,
    String? language,
  }) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            _endpoint,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'message': message,
              'history': [
                for (final turn in history) {'role': turn.role.name, 'content': turn.content},
              ],
              'selectedPlanet': ?selectedPlanet,
              'language': ?language,
            }),
          )
          .timeout(_timeout);
    } on Exception {
      throw const ServiceException(AppMessage(MessageCode.chatUnreachable));
    }

    final body = _decode(response.body);
    if (response.statusCode != 200) {
      throw ServiceException(switch ((_codes[body['code']], body['error'])) {
        (final code?, _) => AppMessage(code),
        (_, final String error) => AppMessage(MessageCode.fromWorker, value: error),
        _ => AppMessage(MessageCode.chatUnavailable, value: '${response.statusCode}'),
      });
    }
    if (body['reply'] case final String reply when reply.trim().isNotEmpty) return reply;
    throw const ServiceException(AppMessage(MessageCode.chatNoReply));
  }

  static Map<String, Object?> _decode(String body) {
    try {
      return jsonDecode(body) as Map<String, Object?>;
    } on Object {
      return const {};
    }
  }
}

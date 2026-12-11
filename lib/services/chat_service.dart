import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/chat_turn.dart';
import 'service_exception.dart';

/// The longest message the chat Worker accepts.
const int maxChatMessageLength = 500;

abstract interface class ChatService {
  /// Returns the assistant's reply, or throws a [ServiceException].
  Future<String> send({required String message, required List<ChatTurn> history, String? selectedPlanet});
}

/// Talks to the Cloudflare Worker in `worker/`, which runs the model and limits
/// how many messages each visitor can send.
class WorkerChatService implements ChatService {
  static const _defaultEndpoint = String.fromEnvironment(
    'CHAT_ENDPOINT',
    defaultValue: 'https://solar-system-chat.belalsaqer.workers.dev',
  );
  static const _timeout = Duration(seconds: 30);

  final http.Client _client;
  final Uri _endpoint;

  WorkerChatService(this._client, {Uri? endpoint}) : _endpoint = endpoint ?? Uri.parse(_defaultEndpoint);

  @override
  Future<String> send({required String message, required List<ChatTurn> history, String? selectedPlanet}) async {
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
            }),
          )
          .timeout(_timeout);
    } on Exception {
      throw const ServiceException('Could not reach the assistant. Check your connection and try again.');
    }

    final body = _decode(response.body);
    if (response.statusCode != 200) {
      throw ServiceException(switch (body['error']) {
        final String error => error,
        _ => 'The assistant is unavailable right now (HTTP ${response.statusCode}). Please try again later.',
      });
    }
    if (body['reply'] case final String reply when reply.trim().isNotEmpty) return reply;
    throw const ServiceException("The assistant didn't send back a reply. Please try again.");
  }

  static Map<String, Object?> _decode(String body) {
    try {
      return jsonDecode(body) as Map<String, Object?>;
    } on Object {
      return const {};
    }
  }
}

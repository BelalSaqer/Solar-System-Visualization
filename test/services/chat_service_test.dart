import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:solar_system_flutter/l10n/l10n.dart';
import 'package:solar_system_flutter/models/app_message.dart';
import 'package:solar_system_flutter/models/chat_turn.dart';
import 'package:solar_system_flutter/services/chat_service.dart';
import 'package:solar_system_flutter/services/service_exception.dart';

import '../support/texts.dart';

void main() {
  Future<String> send(Future<http.Response> Function(http.Request) handler) =>
      WorkerChatService(MockClient(handler), endpoint: Uri.parse('https://chat.test')).send(
        message: 'Hi',
        history: const [ChatTurn(ChatRole.assistant, 'Welcome')],
        selectedPlanet: 'Mars',
        language: 'ar',
      );

  Matcher failsWith(String text) =>
      throwsA(isA<ServiceException>().having((e) => en.messageText(e.message), 'message', contains(text)));

  test('sends the format the Worker expects and returns the reply', () async {
    late Object? body;
    final reply = await send((request) async {
      body = jsonDecode(request.body);
      return http.Response(jsonEncode({'reply': 'Hello'}), 200);
    });
    expect(reply, 'Hello');
    expect(body, {
      'message': 'Hi',
      'history': [
        {'role': 'assistant', 'content': 'Welcome'},
      ],
      'selectedPlanet': 'Mars',
      'language': 'ar',
    });
  });

  test("passes the Worker's own explanation on", () {
    expect(send((_) async => http.Response('{"error":"Limit reached"}', 429)), failsWith('Limit reached'));
  });

  test("has its own text for each of the Worker's codes", () {
    final source = File('worker/src/validation.ts').readAsStringSync();
    final type = source.substring(source.indexOf('export type ErrorCode'));
    final codes = {
      for (final match in RegExp('"([a-z_]+)"').allMatches(type.substring(0, type.indexOf(';')))) match[1]!,
    };
    expect(codes, contains('daily_limit'));
    // The app never sends a bad request, and only a translation can be missing.
    for (final code in codes.difference({'bad_request', 'not_found'})) {
      expect(
        send((_) async => http.Response('{"error":"From the Worker","code":"$code"}', 429)),
        throwsA(isA<ServiceException>().having((e) => e.message.code, 'code', isNot(MessageCode.fromWorker))),
        reason: code,
      );
    }
    expect(send((_) async => http.Response('{"error":"New","code":"new"}', 400)), failsWith('New'));
  });

  test('explains a failure that is not JSON', () {
    expect(send((_) async => http.Response('<html>', 502)), failsWith('HTTP 502'));
    expect(send((_) async => http.Response('[1]', 500)), failsWith('HTTP 500'));
  });

  test('explains a missing connection', () {
    expect(send((_) => throw http.ClientException('offline')), failsWith('Check your connection'));
  });

  testWidgets('a reply that never comes ends in an explanation', (tester) async {
    Object? error;
    send((_) => Future.delayed(const Duration(minutes: 5), () => http.Response('', 200)))
        .then(
          (_) {},
          onError: (Object e) {
            error = e;
          },
        )
        .ignore();
    await tester.pump(const Duration(seconds: 44));
    expect(error, isNull, reason: 'the Worker may need two models');
    await tester.pump(const Duration(seconds: 2));
    expect(error, isA<ServiceException>());
    await tester.pump(const Duration(minutes: 5));
  });

  test('refuses an empty or malformed reply', () {
    expect(send((_) async => http.Response('{"reply":" "}', 200)), failsWith("didn't send back"));
    expect(send((_) async => http.Response('{"reply":3}', 200)), failsWith("didn't send back"));
    expect(send((_) async => http.Response('nonsense', 200)), failsWith("didn't send back"));
  });
}

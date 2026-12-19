import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:solar_system_flutter/models/apod_translation.dart';
import 'package:solar_system_flutter/models/app_message.dart';
import 'package:solar_system_flutter/services/service_exception.dart';
import 'package:solar_system_flutter/services/translation_service.dart';

void main() {
  Future<ApodTranslation> translate(Future<http.Response> Function(http.Request) handler) => WorkerTranslationService(
    MockClient(handler),
    endpoint: Uri.parse('https://chat.test'),
  ).translateApod(DateTime(2026, 2, 9));

  final fails = throwsA(
    isA<ServiceException>().having((e) => e.message.code, 'code', MessageCode.translationUnavailable),
  );

  test('sends only the date and returns the Arabic text', () async {
    late http.Request sent;
    final translation = await translate((request) async {
      sent = request;
      return http.Response.bytes(utf8.encode('{"title":"مجرة","explanation":"غاز وغبار."}'), 200);
    });
    expect('${sent.method} ${sent.url}', 'POST https://chat.test/translate');
    expect(jsonDecode(sent.body), {'date': '2026-02-09'});
    expect(translation.title, 'مجرة');
    expect(translation.explanation, 'غاز وغبار.');
  });

  final failures = <String, Future<http.Response> Function(http.Request)>{
    'no connection': (_) => throw http.ClientException('offline'),
    'the model being down': (_) async => http.Response('{"code":"unavailable"}', 502),
    'the limit': (_) async => http.Response('{"code":"visitor_limit"}', 429),
    'a Worker from before 2.2.0': (_) async => http.Response('{"code":"bad_request"}', 400),
    'a chat reply': (_) async => http.Response('{"reply":"Hi"}', 200),
    'an empty text': (_) async => http.Response('{"title":"A","explanation":" "}', 200),
    'something else than JSON': (_) async => http.Response('<html>', 200),
  };
  for (final MapEntry(key: name, value: handler) in failures.entries) {
    test('explains $name', () => expect(translate(handler), fails));
  }

  testWidgets('a translation that never comes ends in an explanation', (tester) async {
    Object? error;
    translate((_) => Future.delayed(const Duration(minutes: 5), () => http.Response('', 200)))
        .then(
          (_) {},
          onError: (Object e) {
            error = e;
          },
        )
        .ignore();
    await tester.pump(const Duration(seconds: 59));
    expect(error, isNull);
    await tester.pump(const Duration(seconds: 2));
    expect(error, isA<ServiceException>());
    await tester.pump(const Duration(minutes: 5));
  });
}

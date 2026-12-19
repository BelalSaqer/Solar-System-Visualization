import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/models/chat_turn.dart';
import 'package:solar_system_flutter/services/service_exception.dart';
import 'package:solar_system_flutter/state/chat_controller.dart';

import '../support/fakes.dart';
import '../support/texts.dart';

void main() {
  late FakeChatService service;
  late ChatController chat;

  setUp(() {
    service = FakeChatService();
    chat = ChatController(service);
  });
  tearDown(() => chat.dispose());

  test('keeps the conversation and sends the earlier turns along', () async {
    chat.send(' Why is Mars red? ', selectedPlanet: 'Mars');
    await pumpEventQueue();
    chat.send('And Venus?');
    await pumpEventQueue();

    expect(
      [for (final turn in chat.turns) (turn.role, turn.content)],
      [
        (ChatRole.user, 'Why is Mars red?'),
        (ChatRole.assistant, 'Answer to: Why is Mars red?'),
        (ChatRole.user, 'And Venus?'),
        (ChatRole.assistant, 'Answer to: And Venus?'),
      ],
    );
    expect(service.requests.first.history, isEmpty);
    expect(service.requests.first.selectedPlanet, 'Mars');
    expect(service.requests.last.history, hasLength(2));
  });

  test('refuses an empty or too long message, and a second one while waiting', () {
    service.onSend = (_) => Completer<String>().future;
    expect(chat.send('  '), isFalse);
    expect(chat.send('a' * 501), isFalse);
    expect(chat.send('a' * 500), isTrue);
    expect(chat.sending, isTrue);
    expect(chat.send('again'), isFalse);
    expect(service.requests, hasLength(1));
  });

  test('keeps a message that failed and sends it again on retry', () async {
    service.onSend = (_) => throw ServiceException(saying('The assistant is away.'));
    chat.send('Hello?');
    await pumpEventQueue();
    expect(chat.error!.value, 'The assistant is away.');
    expect(chat.sending, isFalse);
    expect(chat.turns.single.content, 'Hello?');

    service.onSend = (_) => 'Hi!';
    chat.retry();
    expect(chat.error, isNull);
    await pumpEventQueue();

    expect([for (final turn in chat.turns) turn.content], ['Hello?', 'Hi!']);
    expect(service.requests.last.message, 'Hello?');
    expect(service.requests.last.history, isEmpty);
  });

  test('retry does nothing when nothing failed', () {
    chat.retry();
    expect(service.requests, isEmpty);
  });

  test('a reply that arrives after dispose is ignored', () async {
    final reply = Completer<String>();
    service.onSend = (_) => reply.future;
    final closed = ChatController(service)
      ..send('Hello?')
      ..dispose();
    reply.complete('Hi!');
    await pumpEventQueue();
    expect(closed.sending, isFalse);
  });
}

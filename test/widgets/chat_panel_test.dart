import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/services/chat_service.dart';
import 'package:solar_system_flutter/state/chat_controller.dart';
import 'package:solar_system_flutter/widgets/chat_panel.dart';

import '../support/app.dart';
import '../support/fakes.dart';
import '../support/texts.dart';

void main() {
  Future<void> showChat(WidgetTester tester, ChatService service, {Locale locale = const Locale('en')}) async {
    useScreen(tester, phone);
    final chat = ChatController(service);
    addTearDown(chat.dispose);
    await tester.pumpWidget(
      inApp(
        ChatPanel(controller: chat, selectedPlanet: 'Saturn'),
        locale: locale,
      ),
    );
  }

  Future<void> ask(WidgetTester tester, String text, {String send = 'Send'}) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.tap(find.byTooltip(send));
    await tester.pump();
  }

  testWidgets('warns that answers can be wrong', (tester) async {
    await showChat(tester, FakeChatService());
    expect(find.text('Answers come from an AI model and can be wrong.'), findsOneWidget);
  });

  testWidgets('sends a message and shows the answer', (tester) async {
    final answer = Completer<String>();
    final service = FakeChatService((_) => answer.future);
    await showChat(tester, service);

    await ask(tester, 'Why does it have rings?');
    expect(find.text('The assistant is typing'), findsOneWidget);
    expect(service.requests.single.selectedPlanet, 'Saturn');

    // A message typed while waiting stays in the field.
    await tester.enterText(find.byType(TextField), 'And the moons?');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    expect(service.requests, hasLength(1));
    expect(find.text('And the moons?'), findsOneWidget);

    answer.complete('Torn-apart moons, probably.');
    await tester.pumpAndSettle();
    expect(find.text('Torn-apart moons, probably.'), findsOneWidget);
    expect(find.text('The assistant is typing'), findsNothing);
  });

  for (final (locale, texts) in [(const Locale('en'), en), (const Locale('ar'), ar)]) {
    testWidgets('every message has its own direction in ${locale.languageCode}', (tester) async {
      const question = 'لماذا المريخ أحمر؟';
      const answer = 'Because of iron oxide.';
      final service = FakeChatService((_) => answer);
      await showChat(tester, service, locale: locale);

      TextDirection? inField() => tester.widget<TextField>(find.byType(TextField)).textDirection;
      expect(inField(), isNull);
      await tester.enterText(find.byType(TextField), question);
      await tester.pump();
      expect(inField(), TextDirection.rtl);

      await ask(tester, question, send: texts.send);
      await tester.pumpAndSettle();
      expect(service.requests.single.language, locale.languageCode);
      expect(tester.widget<Text>(find.text(question)).textDirection, TextDirection.rtl);
      expect(tester.widget<Text>(find.text(answer)).textDirection, TextDirection.ltr);
      // Your own messages are at the end of the line: right, or left in Arabic.
      final yours = tester.getCenter(find.text(question)).dx;
      expect(yours, locale.languageCode == 'ar' ? lessThan(195) : greaterThan(195));
    });
  }

  testWidgets('a new answer is announced, an old one is not', (tester) async {
    await showChat(tester, FakeChatService());
    bool isLive(String text) => tester.getSemantics(find.text(text)).getSemanticsData().flagsCollection.isLiveRegion;

    await ask(tester, 'one');
    await tester.pumpAndSettle();
    expect(isLive('Answer to: one'), isTrue);
    await ask(tester, 'two');
    await tester.pumpAndSettle();
    expect(isLive('Answer to: one'), isFalse);
    expect(isLive('Answer to: two'), isTrue);
  });

  testWidgets('the box grows with a long question', (tester) async {
    await showChat(tester, FakeChatService());
    final oneLine = tester.getSize(find.byType(TextField)).height;
    await tester.enterText(find.byType(TextField), 'Why ' * 60);
    await tester.pump();
    expect(tester.getSize(find.byType(TextField)).height, greaterThan(oneLine * 1.5));
  });

  testWidgets('a message that is too long is not sent or cut off', (tester) async {
    final service = FakeChatService();
    await showChat(tester, service);
    await ask(tester, 'a' * 501);

    expect(service.requests, isEmpty);
    expect(find.text('Too long: 501 of 500 characters'), findsOneWidget);
    expect(find.text('a' * 501), findsOneWidget);
  });

  // The real service with a fake network, so the messages are the ones a visitor sees.
  final failures = <String, (FutureOr<http.Response> Function(), String)>{
    'offline': (() => throw http.ClientException('Failed host lookup'), 'Could not reach the assistant'),
    'timeout': (() => Completer<http.Response>().future, 'Could not reach the assistant'),
    'the limit is reached': (
      () => http.Response('{"error":"You have reached the limit of 20 messages per hour."}', 429),
      'You have reached the limit of 20 messages per hour.',
    ),
    'the model fails': (
      () => http.Response('{"error":"The assistant is unavailable right now."}', 502),
      'The assistant is unavailable right now.',
    ),
    'the answer is not readable': (() => http.Response('<html>', 200), "The assistant didn't send back a reply"),
  };
  for (final MapEntry(key: name, value: (fail, message)) in failures.entries) {
    testWidgets('$name: says what happened, and Retry sends the message again', (tester) async {
      var working = false;
      final client = MockClient((_) async => working ? http.Response('{"reply":"Hello again."}', 200) : await fail());
      await showChat(tester, WorkerChatService(client));

      await ask(tester, 'Hello?');
      await tester.pump(const Duration(seconds: 46));
      expect(find.textContaining(message), findsOneWidget);
      expect(find.text('Hello?'), findsOneWidget);

      working = true;
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Hello again.'), findsOneWidget);
      expect(find.text('Hello?'), findsOneWidget);
      expect(find.textContaining(message), findsNothing);
      await tester.pumpAndSettle();
    });
  }
}

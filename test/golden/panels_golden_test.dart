@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/data/quiz_data.dart';
import 'package:solar_system_flutter/services/saved_apod_service.dart';
import 'package:solar_system_flutter/widgets/info_sheet.dart';

import '../support/app.dart';
import '../support/fakes.dart';

/// Update the pictures on Windows with:
///
///     flutter test --tags golden --update-goldens
void main() {
  Future<void> expectPicture(String name) =>
      expectLater(find.byType(MaterialApp), matchesGoldenFile('pictures/$name.png'));

  for (final (name, size) in const [('phone', phone), ('phone_sideways', phoneSideways)]) {
    testWidgets('planet on $name', (tester) async {
      useScreen(tester, size);
      await SheetHarness().open(tester, InfoPanel.planet);
      await expectPicture('planet_$name');
    });

    testWidgets('quiz on $name', (tester) async {
      useScreen(tester, size);
      await SheetHarness().open(tester, InfoPanel.quiz);
      await tester.tap(find.text('Venus'));
      await tester.pumpAndSettle();
      await expectPicture('quiz_$name');
    });
  }

  testWidgets('timeline', (tester) async {
    useScreen(tester, phone);
    await SheetHarness().open(tester, InfoPanel.timeline);
    await expectPicture('timeline_phone');
  });

  testWidgets('quiz result', (tester) async {
    useScreen(tester, phone);
    final sheet = SheetHarness();
    for (final question in quizQuestions) {
      sheet.quiz
        ..select(question.options.first)
        ..next();
    }
    await sheet.open(tester, InfoPanel.quiz);
    await expectPicture('quiz_result_phone');
  });

  testWidgets('saved picture of the day', (tester) async {
    useScreen(tester, phone);
    // Files are read outside of the test's fake time, so before the sheet opens.
    await tester.pumpWidget(inApp(const SizedBox()));
    final entry = await tester.runAsync(() async {
      await precacheImage(const AssetImage(SavedApodService.picture), tester.element(find.byType(Scaffold)));
      return const SavedApodService().fetchLatest();
    });
    await SheetHarness(saved: FakeApodService(() => entry!)).open(tester, InfoPanel.today);
    await expectPicture('apod_saved_phone');
  });

  testWidgets('chat', (tester) async {
    useScreen(tester, phone);
    final sheet = SheetHarness(
      chat: FakeChatService((message) => 'Mostly water ice, with some rock and dust. They are very thin.'),
    );
    sheet.chat.send("What are Saturn's rings made of?");
    await sheet.open(tester, InfoPanel.chat);
    await expectPicture('chat_phone');
  });
}

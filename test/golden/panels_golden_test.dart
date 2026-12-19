@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/data/quiz_data.dart';
import 'package:solar_system_flutter/l10n/l10n.dart';
import 'package:solar_system_flutter/models/apod_entry.dart';
import 'package:solar_system_flutter/models/apod_translation.dart';
import 'package:solar_system_flutter/services/saved_apod_service.dart';
import 'package:solar_system_flutter/widgets/info_sheet.dart';

import '../support/app.dart';
import '../support/fakes.dart';

/// Update the pictures on Windows with:
///
///     flutter test --tags golden --update-goldens
void main() {
  _pictures(
    const Locale('en'),
    venus: 'Venus',
    question: "What are Saturn's rings made of?",
    answer: 'Mostly water ice, with some rock and dust. They are very thin.',
  );
  _pictures(
    const Locale('ar'),
    suffix: '_ar',
    venus: 'الزهرة',
    question: 'ممَّ تتكون حلقات زحل؟',
    answer: 'معظمها من جليد الماء، مع بعض الصخور والغبار. وهي رقيقة جدًا.',
  );

  testWidgets('ar: translated picture of the day', (tester) async {
    useScreen(tester, phone);
    const locale = Locale('ar');
    await tester.pumpWidget(inApp(const SizedBox(), locale: locale));
    final l10n = textsIn(locale);
    await tester.runAsync(
      () => precacheImage(const AssetImage(SavedApodService.picture), tester.element(find.byType(Scaffold))),
    );
    final sheet = SheetHarness(
      apod: FakeApodService(
        () => ApodEntry(
          title: 'Galaxies in the Furnace',
          date: DateTime(2100),
          explanation: 'Two galaxies collide.',
          pageUrl: 'https://science.nasa.gov/',
          imageAsset: SavedApodService.picture,
          credit: 'NASA, STScI',
        ),
      ),
      translations: FakeTranslationService(
        () => const ApodTranslation(
          title: 'مجرتان في كوكبة الفرن',
          explanation:
              'تظهر المجرة الكبيرة NGC 1316 إلى جانب المجرة الصغيرة NGC 1317 على بعد نحو 60 مليون سنة ضوئية. '
              'وقد التقط Juan-Carlos Muñoz هذه الصورة في 11 ديسمبر 2025.\n\n'
              'تبتعد المجرتان عنا بسرعة 1,760 km/s.',
        ),
      ),
    );
    await sheet.open(tester, InfoPanel.today, locale: locale);
    await tester.ensureVisible(find.text(l10n.apodTranslate));
    await tester.tap(find.text(l10n.apodTranslate));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l10n.apodShowEnglish));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('pictures/apod_translated_phone_ar.png'));
  });
}

void _pictures(
  Locale locale, {
  required String venus,
  required String question,
  required String answer,
  String suffix = '',
}) {
  Future<void> expectPicture(String name) =>
      expectLater(find.byType(MaterialApp), matchesGoldenFile('pictures/$name$suffix.png'));

  group('${locale.languageCode}:', () {
    for (final (name, size) in const [('phone', phone), ('phone_sideways', phoneSideways)]) {
      testWidgets('planet on $name', (tester) async {
        useScreen(tester, size);
        await SheetHarness().open(tester, InfoPanel.planet, locale: locale);
        await expectPicture('planet_$name');
      });

      testWidgets('quiz on $name', (tester) async {
        useScreen(tester, size);
        await SheetHarness().open(tester, InfoPanel.quiz, locale: locale);
        await tester.tap(find.text(venus));
        await tester.pumpAndSettle();
        await expectPicture('quiz_$name');
      });
    }

    testWidgets('timeline', (tester) async {
      useScreen(tester, phone);
      await SheetHarness().open(tester, InfoPanel.timeline, locale: locale);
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
      await sheet.open(tester, InfoPanel.quiz, locale: locale);
      await expectPicture('quiz_result_phone');
    });

    testWidgets('saved picture of the day', (tester) async {
      useScreen(tester, phone);
      // Files are read outside of the test's fake time, so before the sheet opens.
      await tester.pumpWidget(inApp(const SizedBox(), locale: locale));
      final entry = await tester.runAsync(() async {
        await precacheImage(const AssetImage(SavedApodService.picture), tester.element(find.byType(Scaffold)));
        return const SavedApodService().fetchLatest();
      });
      await SheetHarness(saved: FakeApodService(() => entry!)).open(tester, InfoPanel.today, locale: locale);
      await expectPicture('apod_saved_phone');
    });

    testWidgets('chat', (tester) async {
      useScreen(tester, phone);
      final sheet = SheetHarness(chat: FakeChatService((message) => answer));
      sheet.chat.send(question);
      await sheet.open(tester, InfoPanel.chat, locale: locale);
      await expectPicture('chat_phone');
    });
  });
}

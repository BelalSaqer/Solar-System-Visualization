import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/models/app_language.dart';
import 'package:solar_system_flutter/state/language_controller.dart';
import 'package:solar_system_flutter/widgets/info_sheet.dart';
import 'package:solar_system_flutter/widgets/language_switch.dart';
import 'package:solar_system_flutter/widgets/solar_system_view.dart';

import '../support/app.dart';
import '../support/fakes.dart';
import '../support/texts.dart';

void main() {
  Future<void> wait(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Finder button(String label) => find.widgetWithText(OutlinedButton, label);

  for (final size in allScreens) {
    for (final textScale in const [1.0, 2.0]) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        testWidgets('can be used at $size, text × $textScale, in ${locale.languageCode}', (tester) async {
          useScreen(tester, size, textScale: textScale);
          await pumpApp(tester, locale: locale);
          final rect = tester.getRect(find.byType(LanguageSwitch));
          expect((Offset.zero & size).expandToInclude(rect), Offset.zero & size);
          expect(rect.shortestSide, greaterThanOrEqualTo(48));
          expect(find.byType(LanguageSwitch).hitTestable(), findsOneWidget);
        });
      }
    }
  }

  testWidgets('switches both ways and keeps the planet, the pause and the answers', (tester) async {
    useScreen(tester, phone);
    final preferences = FakePreferences(lastPlanet: 'Neptune');
    await pumpApp(tester, preferences: preferences);
    await tester.tap(button(en.pause));
    await tester.tap(button(en.tabQuiz));
    await wait(tester);
    await tester.tap(find.text('Mars'));
    await tester.tap(find.byTooltip(en.close));
    await wait(tester);
    final scene = tester.state(find.byType(SolarSystemView));

    await tester.tap(button('ع'));
    await wait(tester);
    expect(preferences.language, 'ar');
    expect(button(ar.play), findsOneWidget);
    expect(tester.state(find.byType(SolarSystemView)), same(scene));
    expect(tester.widget<SolarSystemView>(find.byType(SolarSystemView)).selectedPlanet.name, 'Neptune');
    await tester.tap(button(InfoPanel.quiz.label(ar)));
    await wait(tester);
    expect(find.text(ar.correct), findsOneWidget);
    await tester.tap(find.byTooltip(ar.close));
    await wait(tester);

    await tester.tap(button('EN'));
    await wait(tester);
    expect(preferences.language, 'en');
    expect(button(en.play), findsOneWidget);
  });

  testWidgets('the credits have the choice too', (tester) async {
    useScreen(tester, phone);
    await pumpApp(tester);
    await tester.tap(find.byTooltip(en.aboutAndCredits));
    await wait(tester);
    await tester.tap(find.text('العربية'));
    await wait(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(button(ar.pause), findsOneWidget);
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final size in const [foldClosed, Size(653, 280), Size(667, 375), Size(390, 420), phone]) {
      testWidgets('the credits can be read with large text at $size in ${locale.languageCode}', (tester) async {
        useScreen(tester, size, textScale: 2);
        final texts = locale.languageCode == 'ar' ? ar : en;
        await pumpApp(tester, locale: locale);
        await tester.tap(find.byTooltip(texts.aboutAndCredits));
        await wait(tester);

        final dialog = find.byType(AlertDialog);
        expect(find.descendant(of: dialog, matching: find.text(texts.close)).hitTestable(), findsOneWidget);
        // The text has most of the height, and its last link can be reached.
        final scrollable = find.descendant(of: dialog, matching: find.byType(Scrollable)).first;
        expect(tester.getSize(scrollable).height, greaterThan(size.height * 0.35));
        await tester.scrollUntilVisible(find.text(texts.allLicences), 60, scrollable: scrollable);
        expect(find.text(texts.allLicences).hitTestable(), findsOneWidget);

        // Each language is one word on one line.
        for (final name in ['English', 'العربية']) {
          final word = tester.renderObject<RenderParagraph>(find.text(name));
          final boxes = word.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: name.length));
          expect({for (final box in boxes) box.top}, hasLength(1), reason: name);
        }
      });
    }
  }

  testWidgets('says so when the language cannot be loaded', (tester) async {
    useScreen(tester, phone);
    final controller = LanguageController(
      AppLanguage.english,
      preferences: FakePreferences(),
      prepare: (_) async => throw StateError('offline'),
      endVisit: () {},
    );
    addTearDown(controller.dispose);
    await pumpApp(tester, language: controller);
    await tester.tap(button('ع'));
    await wait(tester);
    expect(find.text(en.languageFailed), findsOneWidget);
    expect(button(en.pause), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await wait(tester);
  });

  testWidgets('a screen reader hears the full name of the other language', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    expect(find.semantics.byLabel('العربية'), findsOne);
    await pumpApp(tester, locale: const Locale('ar'));
    expect(find.semantics.byLabel('English'), findsOne);
    handle.dispose();
  });
}

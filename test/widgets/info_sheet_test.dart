import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/data/planets_data.dart';
import 'package:solar_system_flutter/widgets/info_sheet.dart';
import 'package:solar_system_flutter/widgets/sheet_header.dart';

import '../support/app.dart';
import '../support/fakes.dart';

void main() {
  double sheetTop(WidgetTester tester) => tester.getTopLeft(find.byType(SheetHeader)).dy;

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.descendant(of: find.byType(TabBar), matching: find.text(label)));
    await tester.pumpAndSettle();
  }

  testWidgets("asks NASA only when the picture's own tab is opened", (tester) async {
    useScreen(tester, phone);
    final apod = FakeApodService.failing();
    final sheet = SheetHarness(apod: apod);
    await sheet.open(tester, InfoPanel.planet);
    await openTab(tester, 'Quiz');
    expect(apod.fetches, 0);

    await openTab(tester, 'Today');
    expect(apod.fetches, 1);
    expect(find.text('NASA is down.'), findsOneWidget);
  });

  for (final size in allScreens) {
    testWidgets('every tab opens its panel on $size', (tester) async {
      useScreen(tester, size);
      await SheetHarness().open(tester, InfoPanel.planet);
      expect(find.text('Quick Facts'), findsOneWidget);
      await openTab(tester, 'Timeline');
      expect(find.text('Astronomical Timeline'), findsOneWidget);
      await openTab(tester, 'Quiz');
      expect(find.text('Question 1 of 10'), findsOneWidget);
      await openTab(tester, 'Today');
      expect(find.text('Retry'), findsOneWidget);
      await openTab(tester, 'Ask AI');
      expect(find.text('Ask the Astronomy Assistant'), findsOneWidget);
    });

    testWidgets('every panel fits $size with text twice as large', (tester) async {
      useScreen(tester, size, textScale: 2);
      for (final panel in InfoPanel.values) {
        await SheetHarness().open(tester, panel);
        expect(find.byType(SheetHeader), findsOneWidget, reason: panel.label);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('everything that can be tapped is large enough and has a name on $size, text twice as large', (
      tester,
    ) async {
      useScreen(tester, size, textScale: 2);
      final handle = tester.ensureSemantics();
      for (final panel in InfoPanel.values) {
        await SheetHarness().open(tester, panel);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline), reason: panel.label);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline), reason: panel.label);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
      }
      handle.dispose();
    });
  }

  testWidgets('scrolling up makes the sheet larger', (tester) async {
    useScreen(tester, phone);
    await SheetHarness().open(tester, InfoPanel.timeline);
    final before = sheetTop(tester);
    await tester.drag(find.text("Newton's Laws"), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(sheetTop(tester), lessThan(before - 100));
    expect(sheetTop(tester), greaterThan(0));
  });

  testWidgets('the sheet is dragged by its header, and closes when pulled down', (tester) async {
    useScreen(tester, phone);
    await SheetHarness().open(tester, InfoPanel.planet);
    final before = sheetTop(tester);
    final handle = tester.getTopLeft(find.byType(SheetHeader)) + const Offset(195, 8);
    await tester.dragFrom(handle, const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(sheetTop(tester), lessThan(before - 80));

    await tester.flingFrom(
      tester.getTopLeft(find.byType(SheetHeader)) + const Offset(195, 8),
      const Offset(0, 400),
      2000,
    );
    await tester.pumpAndSettle();
    expect(find.byType(SheetHeader), findsNothing);
  });

  testWidgets('a tab keeps its place while another one is open', (tester) async {
    useScreen(tester, phone);
    await SheetHarness().open(tester, InfoPanel.timeline);
    // The first drag makes the sheet larger, the others scroll.
    for (var i = 0; i < 4; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -250));
      await tester.pumpAndSettle();
    }
    expect(find.text('Heliocentric Theory').hitTestable(), findsNothing);

    await openTab(tester, 'Quiz');
    await openTab(tester, 'Timeline');
    expect(find.text('Heliocentric Theory').hitTestable(), findsNothing);
  });

  for (final size in [phone, phoneSideways]) {
    testWidgets('the keyboard does not hide the chat box on $size', (tester) async {
      useScreen(tester, size);
      await SheetHarness().open(tester, InfoPanel.chat);
      final keyboard = size == phone ? 336.0 : 200.0;
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();

      final field = tester.getRect(find.byType(TextField));
      expect(field.bottom, lessThanOrEqualTo(size.height - keyboard));
      expect(find.byType(TextField).hitTestable(), findsOneWidget);
    });
  }

  testWidgets('choosing an event closes the sheet', (tester) async {
    useScreen(tester, phone);
    final sheet = SheetHarness();
    await sheet.open(tester, InfoPanel.timeline);
    await tester.tap(find.text("Newton's Laws"));
    await tester.pumpAndSettle();
    expect(sheet.selectedEvents.single.date, '1687');
    expect(find.byType(SheetHeader), findsNothing);
  });

  testWidgets('closing the sheet keeps the answers of the quiz', (tester) async {
    useScreen(tester, phone);
    final sheet = SheetHarness();
    await sheet.open(tester, InfoPanel.quiz);
    await tester.tap(find.text('Mars'));
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await sheet.open(tester, InfoPanel.quiz);
    expect(find.text('Correct'), findsOneWidget);
  });

  testWidgets('shows the selected planet', (tester) async {
    useScreen(tester, phone);
    final sheet = SheetHarness();
    sheet.home.selectPlanet(planets[5]);
    await sheet.open(tester, InfoPanel.planet);
    expect(find.text('Saturn'), findsOneWidget);

    sheet.home.selectPlanet(planets[3]);
    await tester.pump();
    expect(find.text('Mars'), findsOneWidget);
  });

  testWidgets('everything that can be tapped is large enough and has a name', (tester) async {
    useScreen(tester, phone);
    final handle = tester.ensureSemantics();
    for (final panel in InfoPanel.values) {
      await SheetHarness().open(tester, panel);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline), reason: panel.label);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline), reason: panel.label);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
    }
    handle.dispose();
  });
}

import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/data/planets_data.dart';
import 'package:solar_system_flutter/render/solar_system_painter.dart';
import 'package:solar_system_flutter/state/home_controller.dart';
import 'package:solar_system_flutter/theme/arabic_font.dart';
import 'package:solar_system_flutter/widgets/info_sheet.dart';
import 'package:solar_system_flutter/widgets/sheet_header.dart';
import 'package:solar_system_flutter/widgets/solar_system_view.dart';
import 'package:solar_system_flutter/widgets/timeline_panel.dart';
import 'package:solar_system_flutter/widgets/timeline_sidebar.dart';
import 'package:solar_system_flutter/widgets/zoom_buttons.dart';

import '../support/app.dart';
import '../support/texts.dart';

const _arabic = Locale('ar');

void main() {
  SolarSystemPainter painter(WidgetTester tester) =>
      [for (final paint in tester.widgetList<CustomPaint>(find.byType(CustomPaint))) paint.painter]
          .whereType<SolarSystemPainter>()
          .single;

  for (final size in allScreens) {
    for (final textScale in const [1.0, 2.0]) {
      testWidgets('every button of the first screen can be used at $size, text × $textScale', (tester) async {
        useScreen(tester, size, textScale: textScale);
        final handle = tester.ensureSemantics();
        await pumpApp(tester, locale: _arabic);
        final labels = [
          en.pause == ar.pause ? fail('not translated') : ar.pause,
          for (final panel in InfoPanel.values)
            if (panel != InfoPanel.timeline || find.byType(TimelineSidebar).evaluate().isEmpty) panel.label(ar),
        ];
        for (final label in labels) {
          final button = find.widgetWithText(OutlinedButton, label);
          final rect = tester.getRect(button);
          expect((Offset.zero & size).expandToInclude(rect), Offset.zero & size, reason: label);
          expect(button.hitTestable(), findsOneWidget, reason: label);
        }
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });

      testWidgets('every panel fits $size, text × $textScale', (tester) async {
        useScreen(tester, size, textScale: textScale);
        final handle = tester.ensureSemantics();
        for (final panel in InfoPanel.values) {
          await SheetHarness().open(tester, panel, locale: _arabic);
          expect(find.byType(SheetHeader), findsOneWidget, reason: panel.name);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline), reason: panel.name);
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline), reason: panel.name);
          await tester.tap(find.byTooltip(ar.close));
          await tester.pumpAndSettle();
        }
        handle.dispose();
      });
    }
  }

  testWidgets('the sidebar and the zoom buttons are on the left', (tester) async {
    useScreen(tester, desktop);
    await pumpApp(tester, locale: _arabic);
    final sidebar = tester.getRect(find.byType(TimelineSidebar));
    expect(sidebar.left, 0);
    expect(tester.getRect(find.byType(ZoomButtons)).left, inInclusiveRange(sidebar.right, sidebar.right + 16));
  });

  testWidgets('the line of the timeline is on the right of its texts', (tester) async {
    useScreen(tester, phone);
    await tester.pumpWidget(inApp(TimelinePanel(onEventSelect: (_) {}), locale: _arabic));
    final line = tester.getRect(find.byKey(const Key('timeline-line')).first);
    expect(line.left, greaterThan(tester.getRect(find.text(ar.typeDiscovery).first).right));
  });

  testWidgets('the planets are where they are in English', (tester) async {
    useScreen(tester, desktop);
    Future<List<Offset>> places(Locale locale) async {
      await tester.pumpWidget(
        inApp(
          SolarSystemView(
            key: ValueKey(locale),
            planets: planets,
            selectedPlanet: planets[2],
            onSelectPlanet: (_) {},
            orbiting: false,
            cameraRequest: CameraRequest(null),
          ),
          locale: locale,
        ),
      );
      await tester.pump();
      return [for (final body in painter(tester).scene.bodiesByDepth()) body.center];
    }

    final english = await places(const Locale('en'));
    expect(painter(tester).textDirection, TextDirection.ltr);
    expect(await places(_arabic), english);
    expect(painter(tester).textDirection, TextDirection.rtl);
    expect(painter(tester).fontFamily, arabicFont);
  });

  testWidgets('all text is in the Arabic font, without space between the letters', (tester) async {
    useScreen(tester, desktop);
    await pumpApp(tester, locale: _arabic);
    for (final panel in [null, ...InfoPanel.values]) {
      if (panel != null) await SheetHarness().open(tester, panel, locale: _arabic);
      for (final text in tester.renderObjectList<RenderParagraph>(find.byType(RichText))) {
        final style = text.text.style;
        if (style?.fontFamily == 'MaterialIcons') continue;
        final reason = '${panel?.name}: ${text.text.toPlainText()}';
        expect(style?.fontFamily, arabicFont, reason: reason);
        expect(style?.letterSpacing ?? 0, 0, reason: reason);
      }
    }
  });

  test('only l10n.dart imports the Arabic part, and deferred', () {
    final imports = [
      for (final file in Directory('lib').listSync(recursive: true).whereType<File>())
        for (final line in file.readAsLinesSync())
          if (RegExp(r"^(import|export) .*(/|')(arabic|content_ar|app_localizations_ar)\.dart'").hasMatch(line))
            '${file.uri.pathSegments.last}: $line',
    ];
    expect(
      imports,
      unorderedEquals([
        "l10n.dart: import 'arabic.dart' deferred as arabic;",
        "arabic.dart: import 'app_localizations_ar.dart';",
        "arabic.dart: export '../data/content_ar.dart';",
        "app_localizations.dart: import 'app_localizations_ar.dart' deferred as app_localizations_ar;",
      ]),
    );
  });
}

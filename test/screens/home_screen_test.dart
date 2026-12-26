import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/widgets/solar_system_view.dart';
import 'package:solar_system_flutter/widgets/timeline_sidebar.dart';

import '../support/app.dart';
import '../support/fakes.dart';

void main() {
  Future<void> wait(WidgetTester tester, Duration time) async {
    for (var passed = Duration.zero; passed < time; passed += const Duration(milliseconds: 100)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Finder button(String label) => find.widgetWithText(OutlinedButton, label);

  for (final size in allScreens) {
    for (final textScale in const [1.0, 2.0]) {
      testWidgets('every button is on screen and large enough at $size, text × $textScale', (tester) async {
        useScreen(tester, size, textScale: textScale);
        final handle = tester.ensureSemantics();
        await pumpApp(tester);

        for (final label in ['Pause', 'Planet Info', 'Quiz', 'Today', 'Ask AI']) {
          final rect = tester.getRect(button(label));
          expect(
            Offset.zero & size,
            predicate<Rect>((screen) => screen.expandToInclude(rect) == screen),
            reason: label,
          );
          expect(button(label).hitTestable(), findsOneWidget, reason: label);
        }
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }
  }

  testWidgets('the timeline has a button, or a sidebar where there is room', (tester) async {
    useScreen(tester, phone);
    await pumpApp(tester);
    expect(button('Timeline'), findsOneWidget);
    expect(find.byType(TimelineSidebar), findsNothing);

    tester.view.physicalSize = desktop;
    await tester.pump();
    expect(button('Timeline'), findsNothing);
    expect(find.byType(TimelineSidebar), findsOneWidget);
  });

  group('choosing an event', () {
    testWidgets('flies to its planet, and the note goes away by itself', (tester) async {
      useScreen(tester, desktop);
      await pumpApp(tester);
      await tester.tap(find.text('Discovery of Uranus'));
      await wait(tester, const Duration(seconds: 1));

      expect(tester.widget<SolarSystemView>(find.byType(SolarSystemView)).selectedPlanet.name, 'Uranus');
      final note = find.text('Discovery of Uranus (1781): flying to Uranus');
      expect(note, findsOneWidget);

      await wait(tester, const Duration(seconds: 5));
      expect(note, findsNothing);
    });

    for (final size in [phone, phoneSideways]) {
      testWidgets('leaves the buttons free at $size', (tester) async {
        useScreen(tester, size);
        await pumpApp(tester);
        await tester.tap(button('Timeline'));
        await wait(tester, const Duration(seconds: 1));
        await tester.tap(find.text("Galileo's Observations"));
        await wait(tester, const Duration(seconds: 1));

        // The SnackBar widget spans the width; its card is narrower.
        final note = tester.getRect(find.descendant(of: find.byType(SnackBar), matching: find.byType(Material)).first);
        for (final tooltip in ['Zoom in', 'Zoom out', 'Show the whole system']) {
          expect(find.byTooltip(tooltip).hitTestable(), findsOneWidget, reason: tooltip);
          expect(note.overlaps(tester.getRect(find.byTooltip(tooltip))), isFalse, reason: tooltip);
        }
        for (final label in ['Planet Info', 'Timeline', 'Quiz', 'Today', 'Ask AI']) {
          expect(button(label).hitTestable(), findsOneWidget, reason: label);
          final noteText = tester.getRect(find.textContaining("Galileo's Observations (1610)"));
          expect(noteText.overlaps(tester.getRect(button(label))), isFalse, reason: label);
        }
        expect(note.width, lessThanOrEqualTo(size.width));
        await wait(tester, const Duration(seconds: 5));
      });
    }

    testWidgets('with a screen reader, the note waits to be closed', (tester) async {
      useScreen(tester, desktop);
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        accessibleNavigation: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await pumpApp(tester);
      await tester.tap(find.text("Galileo's Observations"));
      await wait(tester, const Duration(seconds: 10));
      expect(find.text("Galileo's Observations (1610): flying to Jupiter"), findsOneWidget);

      await tester.tap(find.byTooltip('Close'));
      await wait(tester, const Duration(seconds: 1));
      expect(find.text("Galileo's Observations (1610): flying to Jupiter"), findsNothing);
    });
  });

  testWidgets('Tab goes through the three zoom buttons one after another', (tester) async {
    useScreen(tester, phone);
    await pumpApp(tester);
    final order = <String?>[];
    for (var i = 0; i < 12; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      order.add(focused?.findAncestorWidgetOfExactType<Tooltip>()?.message);
    }
    final first = order.indexOf('Zoom in');
    expect(order.sublist(first, first + 3), ['Zoom in', 'Zoom out', 'Show the whole system']);
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets('Tab goes through the whole scene, then the timeline, in ${locale.languageCode}', (tester) async {
      useScreen(tester, desktop);
      await pumpApp(tester, locale: locale);
      final inTimeline = <bool>[];
      for (var i = 0; i < 18; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focused = FocusManager.instance.primaryFocus!.context!;
        inTimeline.add(focused.findAncestorWidgetOfExactType<TimelineSidebar>() != null);
      }
      // The scene itself, 3 buttons at the top, 3 to zoom and 4 at the bottom.
      expect(inTimeline.indexOf(true), 11);
      expect(inTimeline.sublist(11), everyElement(isTrue));
    });
  }

  testWidgets('Pause becomes Play', (tester) async {
    await pumpApp(tester);
    await tester.tap(button('Pause'));
    await tester.pump();
    expect(button('Play'), findsOneWidget);
  });

  testWidgets('starts paused when the system asks for less motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpApp(tester);
    expect(button('Play'), findsOneWidget);
  });

  testWidgets('starts with the planet of the last visit', (tester) async {
    useScreen(tester, phone);
    await pumpApp(tester, preferences: FakePreferences(lastPlanet: 'Neptune'));
    await tester.tap(button('Planet Info'));
    await wait(tester, const Duration(seconds: 1));
    expect(find.textContaining('eighth and farthest planet'), findsOneWidget);
  });

  testWidgets('the credits name the textures and their license', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('About and credits'));
    await wait(tester, const Duration(seconds: 1));
    expect(find.textContaining('Solar System Scope, CC BY 4.0'), findsOneWidget);
  });
}

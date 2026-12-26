import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/data/planets_data.dart';
import 'package:solar_system_flutter/models/planet.dart';
import 'package:solar_system_flutter/render/name_labels.dart';
import 'package:solar_system_flutter/render/solar_system_painter.dart';
import 'package:solar_system_flutter/scene/solar_scene.dart';
import 'package:solar_system_flutter/state/home_controller.dart';
import 'package:solar_system_flutter/theme/arabic_font.dart';
import 'package:solar_system_flutter/widgets/solar_system_view.dart';
import 'package:solar_system_flutter/widgets/zoom_buttons.dart';

import '../support/app.dart';

void main() {
  late List<Planet> selected;
  setUp(() => selected = []);

  Future<void> showView(
    WidgetTester tester, {
    Size size = desktop,
    bool orbiting = true,
    CameraRequest? request,
    bool reduceMotion = false,
    EdgeInsets obscured = EdgeInsets.zero,
  }) async {
    useScreen(tester, size);
    await tester.pumpWidget(
      inApp(
        MediaQuery(
          data: MediaQueryData(size: size, disableAnimations: reduceMotion),
          child: SolarSystemView(
            planets: planets,
            selectedPlanet: planets[2],
            onSelectPlanet: selected.add,
            orbiting: orbiting,
            cameraRequest: request ?? _overview,
            obscured: obscured,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  SolarScene scene(WidgetTester tester) =>
      [for (final paint in tester.widgetList<CustomPaint>(find.byType(CustomPaint))) paint.painter]
          .whereType<SolarSystemPainter>()
          .single
          .scene;

  Offset placeOf(WidgetTester tester, String name) =>
      scene(tester).bodiesByDepth().firstWhere((body) => body.planet?.name == name).center;

  Future<void> wait(WidgetTester tester, double seconds) async {
    for (var i = 0; i < seconds * 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('a tap on a planet selects it, a tap on space does nothing', (tester) async {
    await showView(tester);
    await tester.tapAt(placeOf(tester, 'Saturn'));
    expect(selected.single.name, 'Saturn');
    await tester.tapAt(const Offset(4, 4));
    expect(selected, hasLength(1));
  });

  group('the name of the selected planet', () {
    /// Where a text is painted last, and how big it is.
    Rect? lastText(WidgetTester tester) {
      final painter = [for (final paint in tester.widgetList<CustomPaint>(find.byType(CustomPaint))) paint.painter]
          .whereType<SolarSystemPainter>()
          .single;
      final canvas = TestRecordingCanvas();
      painter.paint(canvas, tester.getSize(find.byType(SolarSystemView)));
      final last = canvas.invocations.last.invocation;
      if (last.memberName != #drawParagraph) return null;
      final paragraph = last.positionalArguments[0] as ui.Paragraph;
      return (last.positionalArguments[1] as Offset) & Size(paragraph.longestLine, paragraph.height);
    }

    double widthOf(String name, {String? font, TextDirection direction = TextDirection.ltr}) {
      final text = TextPainter(
        text: TextSpan(
          text: name,
          style: TextStyle(fontSize: 11, fontFamily: font),
        ),
        textDirection: direction,
      )..layout();
      addTearDown(text.dispose);
      return text.width;
    }

    testWidgets('is below it, in the overview and close up', (tester) async {
      await showView(tester, orbiting: false);
      for (final request in [_overview, CameraRequest('Earth')]) {
        await showView(tester, orbiting: false, request: request);
        await wait(tester, 4);
        final earth = scene(tester).bodiesByDepth().firstWhere((body) => body.planet?.name == 'Earth');
        final name = lastText(tester)!;
        expect(name.width, closeTo(widthOf('Earth'), 1));
        expect(name.center.dx, closeTo(earth.center.dx, 1));
        expect(name.top - (earth.center.dy + earth.radius), inInclusiveRange(1, 12));
      }
    });

    group('is never on another planet or the Sun', () {
      /// Follows Earth on a phone, [seconds] after the start. Its name is
      /// above it (true), below it (false) or not there (null).
      Future<bool? Function(double)> followEarth(WidgetTester tester, double seconds) async {
        await showView(tester, size: phone, orbiting: false, request: CameraRequest('Earth'));
        final solar = scene(tester)..advance(seconds, orbiting: true);
        return (double dt) {
          solar.advance(dt, orbiting: true);
          solar.camera.jump();
          final name = lastText(tester);
          if (name == null) return null;
          final bodies = solar.bodiesByDepth();
          for (final body in bodies.where((body) => body.planet?.name != 'Earth')) {
            final center = body.center;
            final nearest = Offset(center.dx.clamp(name.left, name.right), center.dy.clamp(name.top, name.bottom));
            expect((nearest - center).distance, greaterThanOrEqualTo(body.radius - 0.01), reason: '${solar.simTime}');
          }
          return name.center.dy < bodies.firstWhere((body) => body.planet?.name == 'Earth').center.dy;
        };
      }

      testWidgets('but above its own while Venus is below it, and then below it again', (tester) async {
        final nameAfter = await followEarth(tester, 300);
        final places = <bool?>[];
        for (var i = 0; i < 1000; i++) {
          final above = nameAfter(0.25);
          if (places.isEmpty || places.last != above) places.add(above);
        }
        expect(places, [false, true, false]);
      });

      testWidgets('and stays where it is when Venus only just touches its place', (tester) async {
        final nameAfter = await followEarth(tester, 300);
        while (nameAfter(0.1) == false) {}
        for (var i = 0; i < 20; i++) {
          expect(nameAfter(-0.2), isTrue);
          expect(nameAfter(0.2), isTrue);
        }
      });
    });

    testWidgets('is not in a corner that the round planet does not reach', (tester) async {
      await showView(tester);
      final painter = [for (final paint in tester.widgetList<CustomPaint>(find.byType(CustomPaint))) paint.painter]
          .whereType<SolarSystemPainter>()
          .single;
      // 113 pixels from the corner of the view.
      const center = Offset(-80, -80);
      for (final (radius, isThere) in [(100.0, false), (120.0, true)]) {
        final canvas = TestRecordingCanvas();
        painter.layers.planets.paintName(
          canvas,
          SceneBody(planets[4], center, radius),
          painter.scene.camera.projection,
          0,
          bodies: const [],
          name: 'Jupiter',
          style: const LabelStyle(TextDirection.ltr, null, TextScaler.noScaling),
          area: Offset.zero & desktop,
        );
        expect(canvas.invocations.isNotEmpty, isThere, reason: 'radius $radius');
      }
    });

    testWidgets('is in Arabic in the Arabic app', (tester) async {
      await pumpApp(tester, locale: const Locale('ar'));
      expect(lastText(tester)!.width, closeTo(widthOf('الأرض', font: arabicFont, direction: TextDirection.rtl), 1));
    });

    testWidgets('stays in the free part of the view, and goes when the planet does', (tester) async {
      const obscured = EdgeInsets.only(top: 60, bottom: 140);
      await showView(tester, size: phone, orbiting: false, obscured: obscured, request: CameraRequest('Earth'));
      await wait(tester, 4);
      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byTooltip('Zoom in'));
        await wait(tester, 2);
      }
      expect(lastText(tester)!.bottom, lessThanOrEqualTo(phone.height - 140));

      await showView(tester, size: phone, orbiting: false, obscured: obscured, request: CameraRequest('Neptune'));
      await wait(tester, 5);
      expect(lastText(tester), isNull);
    });
  });

  testWidgets('a new request flies to the planet', (tester) async {
    await showView(tester);
    await showView(tester, request: CameraRequest('Mars'));
    await wait(tester, 4);
    expect((placeOf(tester, 'Mars') - const Offset(720, 450)).distance, lessThan(1));
    expect(scene(tester).camera.zoom, greaterThan(3));
  });

  testWidgets('the mouse wheel zooms at the pointer', (tester) async {
    await showView(tester, orbiting: false);
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    final place = placeOf(tester, 'Jupiter');
    mouse.hover(place);
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, -200)));
    await wait(tester, 4);
    expect(scene(tester).camera.zoom, greaterThan(1.5));
    expect((placeOf(tester, 'Jupiter') - place).distance, lessThan(1));

    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 200)));
    await wait(tester, 4);
    expect(scene(tester).camera.zoom, closeTo(1, 0.01));
  });

  testWidgets('two fingers zoom', (tester) async {
    await showView(tester, size: phone, orbiting: false);
    const middle = Offset(195, 422);
    final one = await tester.startGesture(middle - const Offset(40, 0));
    final two = await tester.startGesture(middle + const Offset(40, 0), pointer: 2);
    for (var i = 0; i < 8; i++) {
      await one.moveBy(const Offset(-10, 0));
      await two.moveBy(const Offset(10, 0));
      await tester.pump();
    }
    await one.up();
    await two.up();
    expect(scene(tester).camera.zoom, greaterThan(1.5));
  });

  testWidgets('a drag turns the view and keeps the planet that is followed', (tester) async {
    await showView(tester, request: CameraRequest('Jupiter'));
    final rotation = scene(tester).camera.rotation;
    await tester.dragFrom(const Offset(700, 200), const Offset(150, 30));
    expect(scene(tester).camera.rotation, greaterThan(rotation));
    await wait(tester, 2);
    expect((placeOf(tester, 'Jupiter') - const Offset(720, 450)).distance, lessThan(1));
  });

  testWidgets('the buttons zoom in, out and back to the whole system', (tester) async {
    await showView(tester);
    await tester.tap(find.byTooltip('Zoom in'));
    await wait(tester, 3);
    expect(scene(tester).camera.zoom, closeTo(1.6, 0.01));
    await tester.tap(find.byTooltip('Zoom out'));
    await wait(tester, 3);
    expect(scene(tester).camera.zoom, closeTo(1, 0.01));

    await tester.tap(find.byTooltip('Zoom in'));
    await tester.tap(find.byTooltip('Show the whole system'));
    await wait(tester, 3);
    expect(scene(tester).camera.zoom, 1);
  });

  testWidgets('the keyboard can do it all', (tester) async {
    await showView(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final camera = scene(tester).camera;
    final (rotation, tilt) = (camera.rotation, camera.tilt);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    expect(camera.rotation, greaterThan(rotation));
    expect(camera.tilt, lessThan(tilt));

    await tester.sendKeyEvent(LogicalKeyboardKey.equal);
    await wait(tester, 2);
    expect(camera.zoom, greaterThan(1.5));
    await tester.sendKeyEvent(LogicalKeyboardKey.digit0);
    await wait(tester, 3);
    expect(camera.zoom, 1);
  });

  testWidgets('draws no frames while nothing moves', (tester) async {
    await showView(tester, orbiting: false);
    await wait(tester, 1);
    expect(tester.hasRunningAnimations, isFalse);

    await showView(tester);
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('with reduced motion the camera is there at once', (tester) async {
    await showView(tester, orbiting: false, reduceMotion: true);
    await showView(tester, orbiting: false, reduceMotion: true, request: CameraRequest('Mars'));
    expect((placeOf(tester, 'Mars') - const Offset(720, 450)).distance, lessThan(1));
  });

  testWidgets('a screen reader finds a button for each planet, and can press it', (tester) async {
    final handle = tester.ensureSemantics();
    await showView(tester, request: CameraRequest('Mars'));
    for (final planet in planets) {
      expect(
        find.semantics.byLabel(planet.name).evaluate().single,
        isSemantics(isButton: true, hasTapAction: true, isSelected: planet.name == 'Earth'),
        reason: planet.name,
      );
    }
    tester.semantics.tap(find.semantics.byLabel('Neptune'));
    expect(selected.single.name, 'Neptune');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  for (final size in allScreens) {
    testWidgets('the whole system fits the free part of $size', (tester) async {
      const obscured = EdgeInsets.fromLTRB(0, 60, 0, 60);
      await showView(tester, size: size, obscured: obscured);
      final free = obscured.deflateRect(Offset.zero & size);
      final buttons = tester.getRect(find.byType(ZoomButtons));
      expect(free.expandToInclude(buttons), free);
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 250));
        for (final planet in planets) {
          expect(free.contains(placeOf(tester, planet.name)), isTrue, reason: planet.name);
        }
      }
    });
  }
}

final _overview = CameraRequest(null);

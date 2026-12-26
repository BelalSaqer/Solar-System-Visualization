import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/l10n/l10n.dart';
import 'package:solar_system_flutter/models/apod_entry.dart';
import 'package:solar_system_flutter/models/apod_translation.dart';
import 'package:solar_system_flutter/models/app_message.dart';
import 'package:solar_system_flutter/services/apod_service.dart';
import 'package:solar_system_flutter/services/saved_apod_service.dart';
import 'package:solar_system_flutter/services/service_exception.dart';
import 'package:solar_system_flutter/state/apod_controller.dart';
import 'package:solar_system_flutter/theme/app_theme.dart';
import 'package:solar_system_flutter/widgets/apod_panel.dart';

import '../support/fakes.dart';
import '../support/texts.dart';

const _image = 'https://assets.science.nasa.gov/content/dam/science/galaxy.jpg';
const _smallImage = 'https://assets.science.nasa.gov/dynamicimage/assets/science/galaxy.jpg?w=1200';
const _brokenNote = 'The picture could not be loaded.\n\nIt shows: Two galaxies are merging.';

ApodEntry _entry({bool isVideo = false, String? imageUrl = _image}) => ApodEntry(
  title: 'Galaxies in the Furnace',
  date: DateTime(2026, 12, 11),
  explanation: 'Two galaxies collide.\n\n${'A long explanation follows. ' * 40}',
  pageUrl: 'https://science.nasa.gov/image-article/galaxies/',
  imageUrl: imageUrl,
  alt: 'Two galaxies are merging.',
  credit: 'NASA, STScI',
  isVideo: isVideo,
);

void main() {
  late FakeApodService service;
  late ApodService saved;
  late FakeTranslationService translations;
  setUp(() {
    saved = FakeApodService.failing();
    translations = FakeTranslationService.failing();
  });

  /// Shows the panel and waits for the entry and its picture. Only the addresses in
  /// [images] have a picture. Returns the addresses that were asked for.
  Future<List<String>> showPanel(
    WidgetTester tester, {
    Set<String> images = const {_smallImage},
    bool picturesNeverArrive = false,
    Size size = const Size(390, 844),
    double textScale = 1,
    Locale locale = const Locale('en'),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = ApodController(
      service,
      saved: saved,
      translations: translations,
      now: () => DateTime(2026, 12, 11, 12),
    );
    addTearDown(controller.dispose);

    final requested = <String>[];
    imageCache.clear();
    debugNetworkImageHttpClientProvider = () => _ImageClient((url) {
      requested.add(url);
      if (picturesNeverArrive) return Completer<bool>().future;
      return Future.value(images.contains(url));
    });
    try {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: localizationsDelegatesFor(locale),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAppTheme(locale),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Scaffold(body: ApodPanel(controller: controller)),
        ),
      );
      await _settle(tester);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
    return requested;
  }

  testWidgets('shows progress while the entry loads', (tester) async {
    final answer = Completer<ApodEntry>();
    service = FakeApodService(() => answer.future);
    await showPanel(tester);
    expect(find.bySemanticsLabel("Loading today's picture"), findsOneWidget);

    answer.complete(_entry(imageUrl: null));
    await tester.pump();
    await tester.pump();
    expect(find.text('Galaxies in the Furnace'), findsOneWidget);
  });

  testWidgets('shows the small picture with its description, credit, date and link', (tester) async {
    service = FakeApodService(_entry);
    final requested = await showPanel(tester);

    expect(requested, [_smallImage]);
    expect(find.bySemanticsLabel('Two galaxies are merging.'), findsOneWidget);
    expect(find.text('11 December 2026'), findsOneWidget);
    expect(find.text('Credit: NASA, STScI'), findsOneWidget);
    expect(find.textContaining('is a video'), findsNothing);

    final button = find.widgetWithText(OutlinedButton, "View on NASA's site");
    await tester.scrollUntilVisible(button, 200);
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
  });

  testWidgets('shows the text and progress while the picture loads', (tester) async {
    service = FakeApodService(_entry);
    await showPanel(tester, picturesNeverArrive: true);
    expect(find.bySemanticsLabel('Loading the picture'), findsOneWidget);
    expect(find.text('Galaxies in the Furnace'), findsOneWidget);
  });

  testWidgets('uses the full picture when the small one fails', (tester) async {
    service = FakeApodService(_entry);
    final requested = await showPanel(tester, images: {_image});
    expect(requested, [_smallImage, _image]);
    expect(find.bySemanticsLabel('Two galaxies are merging.'), findsOneWidget);
    expect(find.text(_brokenNote), findsNothing);
  });

  testWidgets('a picture that fails to load does not hide the text', (tester) async {
    service = FakeApodService(_entry);
    final requested = await showPanel(tester, images: {});
    expect(requested, [_smallImage, _image]);
    expect(find.text(_brokenNote), findsOneWidget);
    expect(find.text('Galaxies in the Furnace'), findsOneWidget);
    expect(find.textContaining('Two galaxies collide.'), findsOneWidget);
  });

  testWidgets('an entry without a picture still shows its text', (tester) async {
    service = FakeApodService(() => _entry(imageUrl: null));
    await showPanel(tester);
    expect(find.text('There is no picture to show here today.'), findsOneWidget);
    expect(find.textContaining('Two galaxies collide.'), findsOneWidget);
  });

  testWidgets('a video shows its still picture, says so and links to it', (tester) async {
    service = FakeApodService(() => _entry(isVideo: true));
    await showPanel(tester);
    expect(find.bySemanticsLabel('Two galaxies are merging.'), findsOneWidget);
    expect(find.text("Today's entry is a video: watch it on NASA's site."), findsOneWidget);
    expect(find.text("View on NASA's site"), findsOneWidget);
  });

  testWidgets('a video without a still picture says only that it is a video', (tester) async {
    service = FakeApodService(() => _entry(isVideo: true, imageUrl: null));
    await showPanel(tester);
    expect(find.byType(Image), findsNothing);
    expect(find.text('There is no picture to show here today.'), findsNothing);
    expect(find.text("Today's entry is a video: watch it on NASA's site."), findsOneWidget);
  });

  group('in Arabic', () {
    const arabic = Locale('ar');

    testWidgets("NASA's text stays English, from left to right and marked as English", (tester) async {
      final handle = tester.ensureSemantics();
      service = FakeApodService(_entry);
      await showPanel(tester, locale: arabic);
      expect(find.text(ar.apodEnglishNote), findsOneWidget);
      expect(find.text('11 ديسمبر 2026'), findsOneWidget);

      for (final text in ['Galaxies in the Furnace', 'Two galaxies collide.']) {
        final widget = find.textContaining(text);
        expect(Directionality.of(tester.element(widget)), TextDirection.ltr, reason: text);
        expect(tester.getTopLeft(widget).dx, 20, reason: text);
        expect(tester.getSemantics(widget).getSemanticsData().locale, const Locale('en'), reason: text);
      }
      final picture = tester.getSemantics(find.bySemanticsLabel('Two galaxies are merging.'));
      expect(picture.getSemanticsData().locale, const Locale('en'));
      handle.dispose();
    });

    group('the translation', () {
      final translation = ApodTranslation(
        title: 'مجرتا NGC 1316 وNGC 1317',
        explanation: 'تتصادم مجرتان على بعد 60 مليون سنة ضوئية.\n\n${'يتبع ذلك شرح طويل. ' * 40}',
      );
      const isolatedTitle = 'مجرتا \u2066NGC 1316\u2069 و\u2066NGC 1317\u2069';
      setUp(() {
        service = FakeApodService(_entry);
        translations.onTranslate = () => translation;
      });

      Future<void> press(WidgetTester tester, String label) async {
        final button = find.widgetWithText(OutlinedButton, label);
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      testWidgets('replaces title and explanation together, and goes back', (tester) async {
        final handle = tester.ensureSemantics();
        await showPanel(tester, locale: arabic);
        await press(tester, 'ترجم إلى العربية');

        expect(find.text('ترجمة آلية وقد تحتوي أخطاء'), findsOneWidget);
        expect(find.text(ar.apodEnglishNote), findsNothing);
        expect(find.text('Galaxies in the Furnace'), findsNothing);
        expect(find.textContaining('Two galaxies collide.'), findsNothing);
        for (final text in [isolatedTitle, 'تتصادم مجرتان']) {
          final widget = find.textContaining(text);
          expect(Directionality.of(tester.element(widget)), TextDirection.rtl, reason: text);
          expect(tester.getTopRight(widget).dx, 370, reason: text);
          expect(tester.getSemantics(widget).getSemanticsData().locale, isNot(const Locale('en')), reason: text);
        }
        // These stay as NASA has them.
        expect(find.textContaining('NASA, STScI'), findsOneWidget);
        final picture = tester.getSemantics(find.bySemanticsLabel('Two galaxies are merging.'));
        expect(picture.getSemanticsData().locale, const Locale('en'));

        await press(tester, 'عرض النص الإنجليزي');
        expect(find.text('Galaxies in the Furnace'), findsOneWidget);
        expect(find.text(ar.apodEnglishNote), findsOneWidget);
        expect(find.text(isolatedTitle), findsNothing);

        await press(tester, 'ترجم إلى العربية');
        expect(find.text(isolatedTitle), findsOneWidget);
        expect(translations.dates, [DateTime(2026, 12, 11)]);
        handle.dispose();
      });

      testWidgets('has its button between the note and the text, both ways', (tester) async {
        await showPanel(tester, locale: arabic);
        for (final (label, note, title) in [
          ('ترجم إلى العربية', ar.apodEnglishNote, 'Galaxies in the Furnace'),
          ('عرض النص الإنجليزي', ar.apodTranslationNote, isolatedTitle),
        ]) {
          final button = find.widgetWithText(OutlinedButton, label);
          // On the first screen, without scrolling.
          expect(button.hitTestable(), findsOneWidget, reason: label);
          expect(tester.getRect(button).top, greaterThanOrEqualTo(tester.getRect(find.text(note)).bottom));
          expect(tester.getRect(button).bottom, lessThan(tester.getRect(find.text(title)).top));
          await tester.tap(button);
          await tester.pumpAndSettle();
        }
      });

      testWidgets('can be waited for', (tester) async {
        final answer = Completer<ApodTranslation>();
        translations.onTranslate = () => answer.future;
        await showPanel(tester, locale: arabic);
        await press(tester, 'ترجم إلى العربية');
        final waiting = find.widgetWithText(OutlinedButton, 'جارٍ الترجمة…');
        expect(tester.widget<OutlinedButton>(waiting).enabled, isFalse);
        expect(find.text('Galaxies in the Furnace'), findsOneWidget);
        answer.complete(translation);
        await tester.pumpAndSettle();
        expect(find.text(isolatedTitle), findsOneWidget);
      });

      testWidgets('that fails leaves the English text and the button', (tester) async {
        translations.onTranslate = FakeTranslationService.failing().onTranslate;
        await showPanel(tester, locale: arabic);
        await press(tester, 'ترجم إلى العربية');
        expect(find.text('الترجمة غير متاحة الآن'), findsOneWidget);
        expect(find.text('Galaxies in the Furnace'), findsOneWidget);

        translations.onTranslate = () => translation;
        await press(tester, 'ترجم إلى العربية');
        expect(find.text('الترجمة غير متاحة الآن'), findsNothing);
        expect(find.text(isolatedTitle), findsOneWidget);
      });

      testWidgets('is not offered in English or for the saved picture', (tester) async {
        await showPanel(tester);
        expect(find.byIcon(Icons.translate), findsNothing);

        service = FakeApodService.failing();
        saved = const SavedApodService();
        await tester.pumpWidget(const SizedBox());
        await showPanel(tester, locale: arabic);
        expect(find.text(ar.apodSavedNotice), findsOneWidget);
        expect(find.byIcon(Icons.translate), findsNothing);
      });

      testWidgets('is offered for a video too', (tester) async {
        service = FakeApodService(() => _entry(isVideo: true));
        await showPanel(tester, locale: arabic);
        await press(tester, 'ترجم إلى العربية');
        expect(find.text(isolatedTitle), findsOneWidget);
      });

      for (final size in const [Size(390, 844), Size(844, 390), Size(1440, 900)]) {
        for (final textScale in const [1.0, 2.0]) {
          testWidgets('fits $size, text × $textScale', (tester) async {
            final handle = tester.ensureSemantics();
            await showPanel(tester, locale: arabic, size: size, textScale: textScale);
            final works = translations.onTranslate;
            translations.onTranslate = FakeTranslationService.failing().onTranslate;
            await press(tester, 'ترجم إلى العربية');
            translations.onTranslate = works;
            await press(tester, 'ترجم إلى العربية');
            await tester.ensureVisible(find.byIcon(Icons.translate));
            await tester.pumpAndSettle();
            await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
            await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
            handle.dispose();
          });
        }
      }
    });

    testWidgets('the saved entry is translated, with the same numbers', (tester) async {
      service = FakeApodService.failing();
      saved = const SavedApodService();
      await showPanel(tester, locale: arabic);
      final text = ar.content.savedPicture!;
      expect(find.text(text.title), findsOneWidget);
      expect(find.text(text.explanation), findsOneWidget);
      expect(find.bySemanticsLabel(text.alt), findsOneWidget);
      expect(find.text(ar.apodEnglishNote), findsNothing);
      expect(find.text(ar.apodSavedNotice), findsOneWidget);
      expect(Directionality.of(tester.element(find.text(text.title))), TextDirection.rtl);

      final english = (await tester.runAsync(const SavedApodService().fetchLatest))!;
      List<String> numbers(String text) => [for (final match in RegExp(r'\d[\d,]*').allMatches(text)) match[0]!];
      expect(numbers(text.explanation), numbers(english.explanation));
      expect(numbers(text.alt), numbers(english.alt));
      expect('\n\n'.allMatches(text.explanation).length, '\n\n'.allMatches(english.explanation).length);
    });
  });

  group('the saved entry', () {
    const note = "Showing a saved picture; NASA's service is unavailable";
    final failures = <String, http.Response Function()>{
      'NASA is offline': () => throw http.ClientException('Connection refused'),
      'NASA has a server error': () => http.Response('', 503),
      'NASA sends bad data': () => http.Response('<html>', 200),
    };

    for (final MapEntry(key: name, value: answer) in failures.entries) {
      testWidgets('is shown when $name, with a note and its own date', (tester) async {
        final nasa = NasaApodService(MockClient((_) async => answer()));
        service = FakeApodService(nasa.fetchLatest);
        saved = const SavedApodService();
        await showPanel(tester);

        expect(find.text(note), findsOneWidget);
        expect(find.text('5 September 2026'), findsOneWidget);
        expect(find.text("Chasing the Moon's Shadow"), findsOneWidget);
        expect(find.text('Credit: NASA'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('A total solar eclipse')), findsOneWidget);
      });
    }

    testWidgets('makes room for the live one after Retry', (tester) async {
      service = FakeApodService.failing();
      saved = FakeApodService(() => _entry(imageUrl: null));
      await showPanel(tester);
      expect(find.text(note), findsOneWidget);

      final answer = Completer<ApodEntry>();
      service.onFetch = () => answer.future;
      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(find.text('Trying again…'), findsOneWidget);

      answer.complete(_entry(imageUrl: null));
      await tester.pump();
      await tester.pump();
      expect(find.text(note), findsNothing);
      expect(find.text('Galaxies in the Furnace'), findsOneWidget);
    });

    testWidgets('fits a phone with large text', (tester) async {
      service = FakeApodService.failing();
      saved = FakeApodService(() => _entry(imageUrl: null));
      await showPanel(tester, textScale: 2);
      expect(find.text('Retry'), findsOneWidget);
    });
  });

  // Without the saved entry. The service has a test for each of its messages; the panel shows any of them.
  for (final (code, message) in const [
    (MessageCode.nasaUnreachable, "Could not reach NASA's site. Check your connection and try again."),
    (MessageCode.nasaTimeout, "NASA's site took too long to answer. Please try again."),
    (MessageCode.nasaBusy, 'NASA is getting too many requests right now. Please try again in a few minutes.'),
    (MessageCode.nasaProblem, "NASA's site has a problem right now. Please try again later."),
    (MessageCode.nasaUnreadable, "NASA's answer could not be read. Please try again later."),
    (MessageCode.nasaEmpty, 'NASA has no picture of the day right now. Please try again later.'),
  ]) {
    testWidgets('after "$message", Retry recovers', (tester) async {
      service = FakeApodService(() => throw ServiceException(AppMessage(code)));
      await showPanel(tester);
      expect(find.text(message), findsOneWidget);

      service.onFetch = () => _entry(imageUrl: null);
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Galaxies in the Furnace'), findsOneWidget);
      expect(find.text(message), findsNothing);
    });
  }

  // An overflow fails the test by itself.
  for (final size in const [Size(390, 844), Size(844, 390)]) {
    for (final isVideo in [false, true]) {
      for (final images in const [
        {_smallImage},
        <String>{},
      ]) {
        testWidgets('fits $size with large text (video: $isVideo, pictures: ${images.length})', (tester) async {
          service = FakeApodService(() => _entry(isVideo: isVideo));
          await showPanel(tester, size: size, textScale: 2, images: images);
          final last = isVideo ? find.textContaining('Two galaxies collide.') : find.text("View on NASA's site");
          await tester.scrollUntilVisible(last, 200);
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -5000));
          await tester.pump();
        });
      }
    }
  }
}

/// Lets pictures load and decode, which happens outside the test's fake clock.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

/// Answers with a one-pixel picture, or with 404 when [hasImage] answers false.
class _ImageClient implements HttpClient {
  final Future<bool> Function(String url) hasImage;

  _ImageClient(this.hasImage);

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _ImageRequest(await hasImage(url.toString()));

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

class _ImageRequest implements HttpClientRequest {
  final bool found;

  _ImageRequest(this.found);

  @override
  Future<HttpClientResponse> close() async => _ImageResponse(found);

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

class _ImageResponse extends Stream<List<int>> implements HttpClientResponse {
  static final Uint8List _pixel = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  );

  final bool found;

  _ImageResponse(this.found);

  @override
  int get statusCode => found ? HttpStatus.ok : HttpStatus.notFound;

  @override
  int get contentLength => found ? _pixel.length : 0;

  @override
  HttpClientResponseCompressionState get compressionState => HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    final bytes = found ? Stream<List<int>>.value(_pixel) : const Stream<List<int>>.empty();
    return bytes.listen(onData, onError: onError, onDone: onDone, cancelOnError: cancelOnError);
  }

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/models/apod_entry.dart';
import 'package:solar_system_flutter/models/apod_translation.dart';
import 'package:solar_system_flutter/models/app_message.dart';
import 'package:solar_system_flutter/services/service_exception.dart';
import 'package:solar_system_flutter/state/apod_controller.dart';

import '../support/fakes.dart';
import '../support/texts.dart';

void main() {
  ApodEntry entryOf(DateTime date, [String title = 'A nebula']) =>
      ApodEntry(title: title, date: date, explanation: 'Gas and dust.', pageUrl: 'https://science.nasa.gov/');
  final entry = entryOf(DateTime(2026, 12, 11));
  final savedEntry = entryOf(DateTime(2026, 9, 5), 'An eclipse');
  late FakeApodService service;
  late FakeApodService saved;
  late FakeTranslationService translations;
  late ApodController apod;
  var now = DateTime(2026, 12, 11, 22);

  setUp(() {
    now = DateTime(2026, 12, 11, 22);
    service = FakeApodService(() => entry);
    saved = FakeApodService(() => savedEntry);
    translations = FakeTranslationService(() => const ApodTranslation(title: 'سديم', explanation: 'غاز.'));
    apod = ApodController(service, saved: saved, translations: translations, now: () => now);
  });
  tearDown(() => apod.dispose());

  test('fetches only when opened, and once a day', () async {
    await pumpEventQueue();
    expect(service.fetches, 0);

    apod.open();
    apod.open();
    await pumpEventQueue();
    apod.open();
    await pumpEventQueue();
    expect(service.fetches, 1);
    expect((apod.state as ApodLoaded).entry.title, 'A nebula');

    now = DateTime(2026, 12, 12, 9);
    apod.open();
    await pumpEventQueue();
    expect(service.fetches, 2);
  });

  test('looks for the new picture later the same day when the first one was still yesterday\'s', () async {
    // 05:00 in Berlin is 23:00 the day before in Washington.
    now = DateTime(2026, 12, 12, 5);
    apod.open();
    await pumpEventQueue();

    now = DateTime(2026, 12, 12, 5, 30);
    apod.open();
    await pumpEventQueue();
    expect(service.fetches, 1, reason: 'checked half an hour ago');

    service.onFetch = () => entryOf(DateTime(2026, 12, 12), 'A comet');
    now = DateTime(2026, 12, 12, 9);
    apod.open();
    await pumpEventQueue();
    expect((apod.state as ApodLoaded).entry.title, 'A comet');

    now = DateTime(2026, 12, 12, 20);
    apod.open();
    await pumpEventQueue();
    expect(service.fetches, 2);
  });

  test('a loaded picture stays on screen when a later check fails', () async {
    now = DateTime(2026, 12, 12, 5);
    apod.open();
    await pumpEventQueue();

    service.onFetch = () => throw ServiceException(saying('NASA is down.'));
    now = DateTime(2026, 12, 12, 9);
    final states = <ApodState>[];
    apod.addListener(() => states.add(apod.state));
    apod.open();
    await pumpEventQueue();
    expect(service.fetches, 2);
    expect(states.map((state) => (state as ApodLoaded).entry.title), ['A nebula', 'A nebula']);
    expect(saved.fetches, 0);

    apod.open();
    await pumpEventQueue();
    expect(service.fetches, 2, reason: 'checked again only an hour later');
  });

  group('when NASA fails', () {
    setUp(() => service.onFetch = () => throw ServiceException(saying('NASA is down.')));

    test('shows the saved entry', () async {
      apod.open();
      await pumpEventQueue();
      expect((apod.state as ApodSaved).entry.title, 'An eclipse');
    });

    test('Retry brings the live entry back', () async {
      apod.open();
      await pumpEventQueue();

      service.onFetch = () => entry;
      await apod.retry();
      expect((apod.state as ApodLoaded).entry.title, 'A nebula');
    });

    test('a Retry that fails keeps the saved entry on screen throughout', () async {
      apod.open();
      await pumpEventQueue();

      final states = <ApodState>[];
      apod.addListener(() => states.add(apod.state));
      await apod.retry();
      expect(states.map((state) => (state as ApodSaved).retrying), [true, false]);
    });

    test('opening the panel again asks NASA again', () async {
      apod.open();
      await pumpEventQueue();
      apod.open();
      await pumpEventQueue();
      expect(service.fetches, 2);
    });

    test('gives the reason when the saved entry is missing too', () async {
      saved.onFetch = () => throw ServiceException(saying('Missing.'));
      apod.open();
      await pumpEventQueue();
      expect((apod.state as ApodFailed).message.value, 'NASA is down.');

      service.onFetch = () => entry;
      await apod.retry();
      expect(apod.state, isA<ApodLoaded>());
    });
  });

  group('the translation', () {
    Future<void> open() async {
      apod.open();
      await pumpEventQueue();
    }

    /// The next day, with the next picture.
    Future<void> openNextPicture() async {
      service.onFetch = () => entryOf(DateTime(2026, 12, 12), 'A comet');
      now = DateTime(2026, 12, 12, 9);
      await open();
    }

    test('is asked for once, however often people switch', () async {
      await open();
      expect(translations.dates, isEmpty);
      expect(apod.translation, isNull);

      await apod.toggleTranslation();
      expect(apod.translation?.title, 'سديم');
      await apod.toggleTranslation();
      expect(apod.translation, isNull);
      await apod.toggleTranslation();
      expect(apod.translation?.title, 'سديم');
      expect(translations.dates, [DateTime(2026, 12, 11)]);
    });

    test('is asked for once when the button is pressed twice', () async {
      await open();
      final answer = Completer<ApodTranslation>();
      translations.onTranslate = () => answer.future;
      unawaited(apod.toggleTranslation());
      expect(apod.translating, isTrue);
      await apod.toggleTranslation();
      answer.complete(const ApodTranslation(title: 'سديم', explanation: 'غاز.'));
      await pumpEventQueue();
      expect(apod.translating, isFalse);
      expect(apod.translation, isNotNull);
      expect(translations.dates, hasLength(1));
    });

    test('that fails says so and can be tried again', () async {
      await open();
      final works = translations.onTranslate;
      translations.onTranslate = FakeTranslationService.failing().onTranslate;
      await apod.toggleTranslation();
      expect(apod.translationProblem?.code, MessageCode.translationUnavailable);
      expect(apod.translation, isNull);
      expect(apod.translating, isFalse);

      translations.onTranslate = works;
      await apod.toggleTranslation();
      expect(apod.translationProblem, isNull);
      expect(apod.translation, isNotNull);
    });

    test("doesn't show an old problem when the panel opens again", () async {
      await open();
      translations.onTranslate = FakeTranslationService.failing().onTranslate;
      await apod.toggleTranslation();
      await open();
      expect(apod.translationProblem, isNull);
    });

    test('belongs to its picture: a new one starts in English', () async {
      await open();
      await apod.toggleTranslation();
      await openNextPicture();
      expect((apod.state as ApodLoaded).entry.title, 'A comet');
      expect(apod.translation, isNull);
      await apod.toggleTranslation();
      expect(translations.dates.last, DateTime(2026, 12, 12));
    });

    test('that arrives after the next picture is ignored', () async {
      await open();
      final answer = Completer<ApodTranslation>();
      translations.onTranslate = () => answer.future;
      unawaited(apod.toggleTranslation());
      await openNextPicture();
      expect(apod.translating, isFalse);
      answer.complete(const ApodTranslation(title: 'سديم', explanation: 'غاز.'));
      await pumpEventQueue();
      expect(apod.translation, isNull);
    });

    test('stays when a later look at NASA brings the same picture or none', () async {
      await open();
      await apod.toggleTranslation();
      now = DateTime(2026, 12, 12, 9);
      await open();
      expect(service.fetches, 2);
      service.onFetch = () => throw ServiceException(saying('NASA is down.'));
      now = DateTime(2026, 12, 12, 12);
      await open();
      expect(service.fetches, 3);
      expect(apod.translation, isNotNull);
    });

    test('is not made for the saved entry', () async {
      service.onFetch = () => throw ServiceException(saying('NASA is down.'));
      await open();
      await apod.toggleTranslation();
      expect(translations.dates, isEmpty);
    });
  });

  test('the saved entry is not loaded while NASA works', () async {
    apod.open();
    await pumpEventQueue();
    expect(saved.fetches, 0);
  });
}

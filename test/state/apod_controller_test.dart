import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/models/apod_entry.dart';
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
  late ApodController apod;
  var now = DateTime(2026, 12, 11, 22);

  setUp(() {
    now = DateTime(2026, 12, 11, 22);
    service = FakeApodService(() => entry);
    saved = FakeApodService(() => savedEntry);
    apod = ApodController(service, saved: saved, now: () => now);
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

  test('the saved entry is not loaded while NASA works', () async {
    apod.open();
    await pumpEventQueue();
    expect(saved.fetches, 0);
  });
}

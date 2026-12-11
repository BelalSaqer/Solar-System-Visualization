import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/models/apod_entry.dart';
import 'package:solar_system_flutter/services/service_exception.dart';
import 'package:solar_system_flutter/state/apod_controller.dart';

import '../support/fakes.dart';

void main() {
  final entry = ApodEntry(
    title: 'A nebula',
    date: DateTime(2026, 12, 11),
    explanation: 'Gas and dust.',
    pageUrl: 'https://science.nasa.gov/',
  );
  late FakeApodService service;
  late ApodController apod;
  var now = DateTime(2026, 12, 11, 22);

  setUp(() {
    now = DateTime(2026, 12, 11, 22);
    service = FakeApodService(() => entry);
    apod = ApodController(service, now: () => now);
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

  test('shows the reason after a failure and recovers on retry', () async {
    service.onFetch = () => throw const ServiceException('NASA is down.');
    apod.open();
    await pumpEventQueue();
    expect((apod.state as ApodFailed).message, 'NASA is down.');

    service.onFetch = () => entry;
    await apod.retry();
    expect(apod.state, isA<ApodLoaded>());
  });

  test('opening again after a failure tries again', () async {
    service.onFetch = () => throw const ServiceException('NASA is down.');
    apod.open();
    await pumpEventQueue();
    apod.open();
    await pumpEventQueue();
    expect(service.fetches, 2);
  });
}

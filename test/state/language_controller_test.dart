import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/models/app_language.dart';
import 'package:solar_system_flutter/state/language_controller.dart';

import '../support/fakes.dart';

const _en = AppLanguage.english;
const _ar = AppLanguage.arabic;

void main() {
  late FakePreferences preferences;
  late Future<void> Function(AppLanguage) prepare;
  late int visitsEnded;
  setUp(() {
    preferences = FakePreferences();
    prepare = (_) async {};
    visitsEnded = 0;
  });

  Future<LanguageController> open({String? address, String? visit, String device = 'en'}) async {
    final controller = await LanguageController.open(
      address: address,
      visit: visit,
      device: device,
      preferences: preferences,
      prepare: (language) => prepare(language),
      endVisit: () => visitsEnded++,
    );
    addTearDown(controller.dispose);
    return controller;
  }

  test('opens in the saved language, once it is loaded', () async {
    final loaded = <AppLanguage>[];
    prepare = (language) async => loaded.add(language);
    preferences.language = 'ar';
    expect((await open()).current, _ar);
    expect(loaded, [_ar]);
  });

  test('a language from the address is not saved', () async {
    expect((await open(address: 'ar')).current, _ar);
    expect(preferences.language, isNull);
  });

  test('blocked storage leaves the language of the device', () async {
    preferences.broken = true;
    expect((await open(device: 'ar')).current, _ar);
  });

  test('opens in English when Arabic cannot be loaded', () async {
    prepare = (_) async => throw StateError('offline');
    expect((await open(device: 'ar')).current, _en);
  });

  test('a choice is loaded, shown and saved, and ends the language of the visit', () async {
    final controller = await open(address: 'en');
    final ready = Completer<void>();
    prepare = (_) => ready.future;
    var changes = 0;
    controller.addListener(() => changes++);

    final chosen = controller.choose(_ar);
    await pumpEventQueue();
    expect(controller.current, _en, reason: 'not loaded yet');

    ready.complete();
    expect(await chosen, isTrue);
    expect(controller.current, _ar);
    expect(changes, 1);
    expect(preferences.language, 'ar');
    expect(visitsEnded, 1);
  });

  test('a choice that cannot be loaded changes nothing, and can be tried again', () async {
    final controller = await open();
    prepare = (_) async => throw StateError('offline');
    expect(await controller.choose(_ar), isFalse);
    expect(controller.current, _en);
    expect(preferences.language, isNull);
    expect(visitsEnded, 0);

    prepare = (_) async {};
    expect(await controller.choose(_ar), isTrue);
    expect(controller.current, _ar);
  });

  test('blocked storage does not stop a choice', () async {
    final controller = await open();
    preferences.broken = true;
    expect(await controller.choose(_ar), isTrue);
    expect(controller.current, _ar);
  });

  test('of two quick choices the last one counts', () async {
    final controller = await open();
    final arabic = Completer<void>();
    prepare = (language) => language == _ar ? arabic.future : Future.value();
    final first = controller.choose(_ar);
    expect(await controller.choose(_en), isTrue);
    arabic.complete();
    expect(await first, isTrue);
    expect(controller.current, _en);
    expect(preferences.language, 'en');
  });
}

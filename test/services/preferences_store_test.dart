import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solar_system_flutter/services/preferences_store.dart';

void main() {
  test('starts empty', () async {
    SharedPreferences.setMockInitialValues({});
    final store = DevicePreferencesStore();
    expect(await store.loadBestScore(), isNull);
    expect(await store.loadLastPlanet(), isNull);
  });

  test('reads what version 1 stored', () async {
    SharedPreferences.setMockInitialValues({'best_quiz_score': 8, 'last_selected_planet': 'Mars'});
    final store = DevicePreferencesStore();
    expect(await store.loadBestScore(), 8);
    expect(await store.loadLastPlanet(), 'Mars');
  });

  test('keeps only the best score, zero included', () async {
    SharedPreferences.setMockInitialValues({});
    final store = DevicePreferencesStore();
    expect(await store.recordScore(0), 0);
    expect(await store.recordScore(6), 6);
    expect(await store.recordScore(2), 6);
    expect(await store.loadBestScore(), 6);
  });

  test('remembers the language, under the name that web/index.html reads', () async {
    SharedPreferences.setMockInitialValues({});
    final store = DevicePreferencesStore();
    expect(await store.loadLanguage(), isNull);
    await store.saveLanguage('ar');
    expect(await store.loadLanguage(), 'ar');
    expect((await SharedPreferences.getInstance()).getString('language'), 'ar');
    expect(File('web/index.html').readAsStringSync(), contains("localStorage.getItem('flutter.language')"));
  });

  test('remembers the last planet', () async {
    SharedPreferences.setMockInitialValues({});
    final store = DevicePreferencesStore();
    await store.saveLastPlanet('Venus');
    await store.saveLastPlanet('Earth');
    expect(await store.loadLastPlanet(), 'Earth');
  });
}

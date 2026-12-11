import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/services/apod_service.dart';

void main() {
  group('resolveNasaApiKey', () {
    test('falls back to DEMO_KEY when not provided', () {
      expect(resolveNasaApiKey(''), nasaDemoKey);
    });

    test('falls back to DEMO_KEY when blank', () {
      expect(resolveNasaApiKey('   '), nasaDemoKey);
    });

    test('keeps an explicit DEMO_KEY as-is', () {
      expect(resolveNasaApiKey('DEMO_KEY'), nasaDemoKey);
    });

    test('uses a real key, trimmed', () {
      expect(resolveNasaApiKey('  abc123  '), 'abc123');
    });
  });

  test('tests run without NASA_API_KEY, so the service reports DEMO_KEY', () {
    expect(NasaApodService.usingDemoKey, isTrue);
  });

  test('warnIfUsingDemoKey logs a warning when the key is missing', () {
    final logged = <String?>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => logged.add(message);
    addTearDown(() => debugPrint = original);

    NasaApodService.warnIfUsingDemoKey();

    expect(logged, hasLength(1));
    expect(logged.single, contains('NASA_API_KEY was not provided'));
  });
}

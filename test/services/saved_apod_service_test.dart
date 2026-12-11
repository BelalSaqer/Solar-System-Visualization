import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/services/saved_apod_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the saved entry comes with the app, complete and credited', () async {
    final entry = await const SavedApodService().fetchLatest();
    expect(entry.title, "Chasing the Moon's Shadow");
    expect(entry.credit, 'NASA');
    expect(entry.copyright, isNull);
    expect(entry.alt, isNotEmpty);
    expect(entry.explanation, isNot(contains('<')));
    expect(entry.pageUrl, startsWith('https://science.nasa.gov/'));
    expect(File(entry.imageAsset!).lengthSync(), lessThan(150 * 1024));
  });
}

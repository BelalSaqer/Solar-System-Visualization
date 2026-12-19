import 'dart:async';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/l10n/l10n.dart';

/// Runs before the tests of every file. Loads the fonts the app really uses:
/// the test font draws each letter as a wide square, so nothing has its real size.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final folder = Directory('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts');
  // The capitals in the file names differ between versions of Flutter.
  final files = {
    for (final file in folder.listSync().whereType<File>()) file.uri.pathSegments.last.toLowerCase(): file,
  };
  await _load('Roboto', [
    for (final weight in ['regular', 'medium', 'bold']) files['roboto-$weight.ttf']!,
  ]);
  await _load('MaterialIcons', [files['materialicons-regular.otf']!]);
  await _load('LanguageNames', [File('assets/fonts/LanguageNames.ttf')]);
  await prepareLanguage(const Locale('ar'));
  await testMain();
}

Future<void> _load(String family, List<File> files) {
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(file.readAsBytes().then(ByteData.sublistView));
  }
  return loader.load();
}

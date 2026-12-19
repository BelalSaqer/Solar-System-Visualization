import 'package:flutter/services.dart';

/// Roboto, the font of the English app, has no Arabic letters.
const String arabicFont = 'IBM Plex Sans Arabic';

/// Loads [arabicFont]. Until then its letters can't be drawn, so wait for it before
/// showing Arabic.
Future<void> loadArabicFont() {
  final loader = FontLoader(arabicFont);
  for (final weight in ['Regular', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-$weight.ttf'));
  }
  return loader.load();
}

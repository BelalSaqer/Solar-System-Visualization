import 'dart:ui' show TextDirection;

final _firstLetter = RegExp(
  '([A-Za-z\u00C0-\u02AF\u0370-\u058F\u0900-\u1FFF\u2C00-\uD7FF])|([\u05D0-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFC])',
);

/// The direction of the first letter in [text], or null if it has none. For text
/// that may be in another language than the app.
TextDirection? directionOf(String text) {
  final match = _firstLetter.firstMatch(text);
  if (match == null) return null;
  return match[1] == null ? TextDirection.rtl : TextDirection.ltr;
}

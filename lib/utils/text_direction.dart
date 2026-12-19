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

/// Latin names and what belongs to them: "NGC 1316", "3I/ATLAS", "J. Smith", "40 km/s", "15 °C".
/// Without lookbehind, which Safari before 16.4 can't read.
final _latinRun = RegExp(
  '(?:[-−]?[0-9][0-9.,]*(?: ?(?=°[CFK])| (?=[a-zµ]|AU(?![A-Za-z]))|(?=[A-Za-z])))?'
  '(?:[A-Z][a-z]?[.] ?(?=[A-Z]))*°?[$_latin][${_latin}0-9]*'
  "(?:[ ./:+&'’–-](?:[A-Z][a-z]?[.] ?(?=[A-Z]))*[${_latin}0-9]+)*",
);
const _latin = 'A-Za-zµ\u00C0-\u02AF';

/// Keeps the parts of Latin names and units in their order inside Arabic [text]:
/// otherwise "40 km" would be shown as "km 40".
String isolateLatin(String text) => text.replaceAllMapped(_latinRun, (match) => '\u2066${match[0]}\u2069');

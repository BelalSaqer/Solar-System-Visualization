import 'dart:ui';

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart' show TextPainter, TextScaler, TextSpan, TextStyle;

/// How the names in the scene are written. They are laid out again when this changes.
@immutable
class LabelStyle {
  final TextDirection textDirection;
  final String? fontFamily;
  final TextScaler textScaler;

  const LabelStyle(this.textDirection, this.fontFamily, this.textScaler);

  @override
  bool operator ==(Object other) =>
      other is LabelStyle &&
      other.textDirection == textDirection &&
      other.fontFamily == fontFamily &&
      other.textScaler == textScaler;

  @override
  int get hashCode => Object.hash(textDirection, fontFamily, textScaler);
}

/// The names of the spacecraft and of the selected planet, kept from frame to frame.
class NameLabels {
  final Map<(String, Color), TextPainter> _labels = {};
  LabelStyle? _style;

  TextPainter get(String name, Color color, LabelStyle style) {
    if (style != _style) {
      dispose();
      _style = style;
    }
    return _labels[(name, color)] ??= TextPainter(
      text: TextSpan(
        text: name,
        style: TextStyle(
          color: color,
          fontFamily: style.fontFamily,
          fontSize: 11,
          shadows: const [Shadow(blurRadius: 3), Shadow(blurRadius: 3)],
        ),
      ),
      textDirection: style.textDirection,
      textScaler: style.textScaler,
    )..layout();
  }

  void dispose() {
    for (final label in _labels.values) {
      label.dispose();
    }
    _labels.clear();
  }
}

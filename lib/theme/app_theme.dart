import 'package:material_ui/material_ui.dart';

/// Every text colour here has a contrast of at least 4.5:1 on [background] and [surface].
abstract final class AppColors {
  static const Color background = Color(0xFF05050A);
  static const Color surface = Color(0xFF121018);

  /// Messages and replies, on top of [surface].
  static const Color raisedSurface = Color(0xFF2A2537);

  /// Fills behind white text. Too dark to be used for text: see [accent].
  static const Color primary = Color(0xFF7C33FF);

  /// The purple for headings, links and icons.
  static const Color accent = Color(0xFFB794FF);

  static const Color text = Colors.white;
  static const Color bodyText = Color(0xFFD1D5DB);
  static const Color mutedText = Color(0xFF9CA3AF);
  static const Color errorText = Color(0xFFF87171);

  /// Fills behind white text.
  static const Color correct = Color(0xFF15803D);
  static const Color wrong = Color(0xFFB91C1C);
}

/// A white ring around the button that has the keyboard focus. Otherwise null,
/// which leaves the button's own border in place.
final _focusRing = WidgetStateProperty.resolveWith(
  (states) => states.contains(WidgetState.focused) ? const BorderSide(color: AppColors.text, width: 2) : null,
);

final _buttonStyle = ButtonStyle(minimumSize: const WidgetStatePropertyAll(Size(48, 48)), side: _focusRing);

/// For buttons on top of the solar system: dark enough to read in front of the Sun.
final ButtonStyle sceneButtonStyle = ButtonStyle(
  backgroundColor: WidgetStatePropertyAll(Colors.black.withValues(alpha: 0.6)),
  foregroundColor: const WidgetStatePropertyAll(AppColors.text),
  shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
);

ThemeData buildAppTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    // The defaults on computers shrink buttons below 48 pixels, but many of those have a touch screen.
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    scaffoldBackgroundColor: AppColors.background,
    focusColor: AppColors.accent.withValues(alpha: 0.3),
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.accent,
      secondary: AppColors.accent,
      surface: AppColors.surface,
    ),
    textTheme: base.textTheme.apply(bodyColor: AppColors.text, displayColor: AppColors.text),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.raisedSurface,
      contentTextStyle: base.textTheme.bodyMedium?.copyWith(color: AppColors.text),
      actionTextColor: AppColors.accent,
      closeIconColor: AppColors.text,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: _buttonStyle.merge(
        FilledButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: AppColors.text),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(style: _buttonStyle),
    textButtonTheme: TextButtonThemeData(style: _buttonStyle),
    iconButtonTheme: IconButtonThemeData(style: _buttonStyle),
  );
}

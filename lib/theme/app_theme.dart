import 'package:material_ui/material_ui.dart';

/// Every text colour here has a contrast of at least 4.5:1 on [background] and [surface].
abstract final class AppColors {
  static const Color background = Color(0xFF05050A);
  static const Color surface = Color(0xFF121018);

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

ThemeData buildAppTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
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
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: AppColors.text),
    ),
  );
}

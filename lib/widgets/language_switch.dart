import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/app_language.dart';
import '../state/language_controller.dart';
import '../theme/app_theme.dart';
import '../theme/arabic_font.dart';

/// "ع" or "EN": the other language.
class LanguageSwitch extends StatelessWidget {
  final LanguageController controller;

  const LanguageSwitch({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final toArabic = context.l10n.localeName == 'en';
    final other = toArabic ? AppLanguage.arabic : AppLanguage.english;
    return OutlinedButton(
      onPressed: () => chooseLanguage(context, controller, other),
      style: sceneButtonStyle.copyWith(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
      ),
      child: Text(
        toArabic ? 'ع' : 'EN',
        semanticsLabel: other.ownName,
        style: toArabic ? const TextStyle(fontFamily: languageNamesFont, fontSize: 18, height: 1.2) : null,
      ),
    );
  }
}

/// Both languages by their own names, with the current one marked.
class LanguageChoice extends StatelessWidget {
  final ValueChanged<AppLanguage> onChoose;

  const LanguageChoice({super.key, required this.onChoose});

  @override
  Widget build(BuildContext context) {
    final current = AppLanguage.fromCode(context.l10n.localeName)!;
    return SegmentedButton<AppLanguage>(
      // Side by side, large text would break inside the words on a narrow screen.
      direction: Axis.vertical,
      // The usual round ends would cut into the first and last letters.
      style: SegmentedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      segments: [
        for (final language in AppLanguage.values)
          ButtonSegment(
            value: language,
            label: Text(
              language.ownName,
              style: language == AppLanguage.arabic && current != language
                  ? const TextStyle(fontFamily: languageNamesFont)
                  : null,
            ),
          ),
      ],
      selected: {current},
      onSelectionChanged: (selected) => onChoose(selected.single),
    );
  }
}

/// Switches the app to [language], or says that it could not be loaded.
Future<void> chooseLanguage(BuildContext context, LanguageController controller, AppLanguage language) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.l10n.languageFailed;
  final changed = await controller.choose(language);
  // Also removes a note in the old language.
  messenger.clearSnackBars();
  if (!changed) messenger.showSnackBar(SnackBar(content: Text(failed)));
}

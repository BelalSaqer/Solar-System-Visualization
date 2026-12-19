import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../state/apod_controller.dart';
import '../theme/app_theme.dart';

/// Switches between NASA's English text and a machine translation, with the reason below if that fails.
class ApodTranslateButton extends StatelessWidget {
  final ApodController controller;

  const ApodTranslateButton({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final problem = controller.translationProblem;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: controller.translating ? null : controller.toggleTranslation,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.accent,
            side: const BorderSide(color: AppColors.accent),
            minimumSize: const Size(88, 48),
          ),
          icon: const Icon(Icons.translate, size: 18),
          label: Text(
            controller.translating
                ? l10n.apodTranslating
                : controller.translation == null
                ? l10n.apodTranslate
                : l10n.apodShowEnglish,
          ),
        ),
        if (problem != null)
          Semantics(
            liveRegion: true,
            child: Text(l10n.messageText(problem), style: const TextStyle(color: AppColors.bodyText)),
          ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../state/language_controller.dart';
import '../theme/app_theme.dart';
import 'credits_dialog.dart';
import 'language_switch.dart';

/// Pause, language and credits, above the solar system. In two lines if large
/// text needs it on a narrow screen.
class ControlsBar extends StatelessWidget {
  /// Of one line.
  static const double height = 48;

  final bool orbiting;
  final VoidCallback onToggleOrbiting;
  final LanguageController language;

  const ControlsBar({super.key, required this.orbiting, required this.onToggleOrbiting, required this.language});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: onToggleOrbiting,
          style: sceneButtonStyle,
          icon: Icon(orbiting ? Icons.pause : Icons.play_arrow),
          label: Text(orbiting ? context.l10n.pause : context.l10n.play),
        ),
        LanguageSwitch(controller: language),
        IconButton.outlined(
          onPressed: () => showCredits(context, language),
          tooltip: context.l10n.aboutAndCredits,
          style: sceneButtonStyle,
          icon: const Icon(Icons.info_outline),
        ),
      ],
    );
  }
}

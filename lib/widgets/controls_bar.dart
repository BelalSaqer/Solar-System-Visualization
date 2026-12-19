import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import 'credits_dialog.dart';

/// Pause and credits, above the solar system.
class ControlsBar extends StatelessWidget {
  static const double height = 48;

  final bool orbiting;
  final VoidCallback onToggleOrbiting;

  const ControlsBar({super.key, required this.orbiting, required this.onToggleOrbiting});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: onToggleOrbiting,
          style: sceneButtonStyle,
          icon: Icon(orbiting ? Icons.pause : Icons.play_arrow),
          label: Text(orbiting ? context.l10n.pause : context.l10n.play),
        ),
        IconButton.outlined(
          onPressed: () => showCredits(context),
          tooltip: context.l10n.aboutAndCredits,
          style: sceneButtonStyle,
          icon: const Icon(Icons.info_outline),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'credits_dialog.dart';

/// Pause and credits, above the solar system.
class ControlsBar extends StatelessWidget {
  final bool orbiting;
  final VoidCallback onToggleOrbiting;

  const ControlsBar({super.key, required this.orbiting, required this.onToggleOrbiting});

  @override
  Widget build(BuildContext context) {
    final background = Colors.black.withValues(alpha: 0.5);
    final side = BorderSide(color: Colors.white.withValues(alpha: 0.15));
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        ElevatedButton.icon(
          onPressed: onToggleOrbiting,
          style: ElevatedButton.styleFrom(
            backgroundColor: background,
            foregroundColor: AppColors.text,
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: side),
          ),
          icon: Icon(orbiting ? Icons.pause : Icons.play_arrow),
          label: Text(orbiting ? 'Pause' : 'Play'),
        ),
        IconButton(
          onPressed: () => showCredits(context),
          tooltip: 'About and credits',
          style: IconButton.styleFrom(
            backgroundColor: background,
            foregroundColor: AppColors.text,
            fixedSize: const Size.square(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: side),
          ),
          icon: const Icon(Icons.info_outline),
        ),
      ],
    );
  }
}

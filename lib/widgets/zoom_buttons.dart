import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';

/// Zoom for people without a wheel or a second finger, and the way back to the
/// whole system.
class ZoomButtons extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onReset;

  const ZoomButtons({super.key, required this.onZoomIn, required this.onZoomOut, required this.onReset});

  @override
  Widget build(BuildContext context) {
    // One group, so screen readers and the Tab key go through all three together.
    return FocusTraversalGroup(
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            _button(Icons.add, context.l10n.zoomIn, onZoomIn),
            _button(Icons.remove, context.l10n.zoomOut, onZoomOut),
            _button(Icons.zoom_out_map, context.l10n.showWholeSystem, onReset),
          ],
        ),
      ),
    );
  }

  Widget _button(IconData icon, String tooltip, VoidCallback onPressed) {
    return IconButton.outlined(onPressed: onPressed, tooltip: tooltip, style: sceneButtonStyle, icon: Icon(icon));
  }
}

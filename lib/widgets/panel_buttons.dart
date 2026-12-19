import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import 'info_sheet.dart';

/// The buttons at the bottom that open the panels. They fit on one row on a
/// phone, and wrap when the text is enlarged.
class PanelButtons extends StatelessWidget {
  final List<InfoPanel> panels;
  final ValueChanged<InfoPanel> onOpen;

  const PanelButtons({super.key, required this.panels, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        for (final panel in panels)
          OutlinedButton(
            onPressed: () => onOpen(panel),
            style: sceneButtonStyle.copyWith(
              minimumSize: const WidgetStatePropertyAll(Size(56, 48)),
              padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8, vertical: 6)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                Icon(panel.icon, size: 20, color: AppColors.accent),
                Text(panel.label(context.l10n), style: const TextStyle(fontSize: 12, height: 1.2)),
              ],
            ),
          ),
      ],
    );
  }
}

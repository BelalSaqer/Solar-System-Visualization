import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'info_sheet.dart';

/// The buttons at the bottom that open the panels.
class PanelButtons extends StatelessWidget {
  final ValueChanged<InfoPanel> onOpen;

  const PanelButtons({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        for (final panel in InfoPanel.values)
          OutlinedButton(
            onPressed: () => onOpen(panel),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.black.withValues(alpha: 0.5),
              foregroundColor: AppColors.text,
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Text(panel.label),
          ),
      ],
    );
  }
}

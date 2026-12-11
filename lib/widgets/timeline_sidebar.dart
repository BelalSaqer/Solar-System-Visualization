import 'package:material_ui/material_ui.dart';

import '../models/historical_event.dart';
import '../theme/app_theme.dart';
import 'timeline_panel.dart';

/// The timeline beside the solar system, on wide screens.
class TimelineSidebar extends StatelessWidget {
  final HistoricalEvent? selectedEvent;
  final ValueChanged<HistoricalEvent> onEventSelect;

  const TimelineSidebar({super.key, required this.selectedEvent, required this.onEventSelect});

  @override
  Widget build(BuildContext context) {
    final event = selectedEvent;
    return Container(
      width: 380,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(left: BorderSide(color: AppColors.primary.withValues(alpha: 0.2))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: TimelinePanel(onEventSelect: onEventSelect)),
          if (event != null)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Selected Event:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('${event.title} (${event.date})'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

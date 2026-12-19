import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/historical_event.dart';
import '../theme/app_theme.dart';
import 'timeline_panel.dart';

/// The timeline beside the solar system, on wide screens.
class TimelineSidebar extends StatelessWidget {
  static const double width = 380;

  final HistoricalEvent? selectedEvent;
  final ValueChanged<HistoricalEvent> onEventSelect;

  const TimelineSidebar({super.key, required this.selectedEvent, required this.onEventSelect});

  @override
  Widget build(BuildContext context) {
    final event = selectedEvent;
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: BorderDirectional(start: BorderSide(color: AppColors.primary.withValues(alpha: 0.2))),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: TimelinePanel(onEventSelect: onEventSelect)),
            // Never more than a quarter of the height, so the list stays usable.
            if (event != null)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: constraints.maxHeight / 4),
                child: _SelectedEvent(event),
              ),
          ],
        ),
      ),
    );
  }
}

class _SelectedEvent extends StatelessWidget {
  final HistoricalEvent event;

  const _SelectedEvent(this.event);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.raisedSurface, borderRadius: BorderRadius.circular(10)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.selectedEvent, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(context.l10n.eventWithYear(context.content.events[event.id]!.title, event.date)),
          ],
        ),
      ),
    );
  }
}

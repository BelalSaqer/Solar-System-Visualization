import 'package:material_ui/material_ui.dart';

import '../data/timeline_data.dart';
import '../l10n/l10n.dart';
import '../models/historical_event.dart';
import '../theme/app_theme.dart';
import 'panel_parts.dart';

/// Light enough to be read on a badge of the same colour: see [eventTypeBadgeColor].
Color eventTypeColor(HistoricalEventType type) => switch (type) {
  HistoricalEventType.mission => const Color(0xFF4ADE80),
  HistoricalEventType.discovery => const Color(0xFF7CB5FF),
  HistoricalEventType.theory => const Color(0xFFD0A2FF),
  HistoricalEventType.observation => const Color(0xFFFDA04E),
};

Color eventTypeBadgeColor(HistoricalEventType type) => eventTypeColor(type).withValues(alpha: 0.2);

class TimelinePanel extends StatelessWidget {
  final ValueChanged<HistoricalEvent> onEventSelect;

  const TimelinePanel({super.key, required this.onEventSelect});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        PanelTitle(context.l10n.timelineTitle),
        const SizedBox(height: 12),
        for (final (index, event) in historicalEvents.indexed)
          _TimelineEntry(event: event, isLast: index == historicalEvents.length - 1, onTap: () => onEventSelect(event)),
      ],
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  final HistoricalEvent event;
  final bool isLast;
  final VoidCallback onTap;

  const _TimelineEntry({required this.event, required this.isLast, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Stack(
      // The line runs on to the next entry's dot.
      clipBehavior: Clip.none,
      children: [
        if (!isLast)
          const PositionedDirectional(
            key: Key('timeline-line'),
            start: 5,
            top: 28,
            bottom: -8,
            width: 2,
            child: ColoredBox(color: Colors.white24),
          ),
        PositionedDirectional(
          start: 0,
          top: 12,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: eventTypeColor(event.type), shape: BoxShape.circle),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 22, bottom: 12),
          child: MergeSemantics(
            child: Semantics(
              button: true,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(padding: const EdgeInsets.all(8), child: _buildText(context.l10n)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildText(AppLocalizations l10n) {
    final text = l10n.content.events[event.id]!;
    const bodyStyle = TextStyle(color: AppColors.mutedText, fontSize: 14, height: 1.4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Text(event.date, style: bodyStyle.copyWith(fontWeight: FontWeight.w500)),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Text(
              text.title,
              style: const TextStyle(color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w600),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: eventTypeBadgeColor(event.type), borderRadius: BorderRadius.circular(4)),
              child: Text(
                l10n.eventTypeName(event.type),
                style: TextStyle(color: eventTypeColor(event.type), fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        Text(text.description, style: bodyStyle),
      ],
    );
  }
}

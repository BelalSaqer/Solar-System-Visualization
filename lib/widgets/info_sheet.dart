import 'package:material_ui/material_ui.dart';

import '../models/historical_event.dart';
import '../state/apod_controller.dart';
import '../state/chat_controller.dart';
import '../state/home_controller.dart';
import '../state/quiz_controller.dart';
import '../theme/app_theme.dart';
import 'apod_panel.dart';
import 'chat_panel.dart';
import 'planet_info_panel.dart';
import 'quiz_panel.dart';
import 'timeline_panel.dart';

enum InfoPanel {
  planet('Planet Info'),
  timeline('Timeline'),
  quiz('Quiz'),
  today('Today'),
  chat('Ask AI');

  final String label;

  const InfoPanel(this.label);
}

Future<void> showInfoSheet(
  BuildContext context, {
  required InfoPanel initialPanel,
  required HomeController home,
  required QuizController quiz,
  required ChatController chat,
  required ApodController apod,
  required ValueChanged<HistoricalEvent> onEventSelect,
}) {
  final isNarrow = MediaQuery.sizeOf(context).width <= 900;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => DraggableScrollableSheet(
      initialChildSize: isNarrow ? 0.55 : 0.82,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => InfoSheet(
        initialPanel: initialPanel,
        home: home,
        quiz: quiz,
        chat: chat,
        apod: apod,
        onEventSelect: (event) {
          onEventSelect(event);
          Navigator.of(context).pop();
        },
      ),
    ),
  );
}

class InfoSheet extends StatefulWidget {
  final InfoPanel initialPanel;
  final HomeController home;
  final QuizController quiz;
  final ChatController chat;
  final ApodController apod;
  final ValueChanged<HistoricalEvent> onEventSelect;

  const InfoSheet({
    super.key,
    required this.initialPanel,
    required this.home,
    required this.quiz,
    required this.chat,
    required this.apod,
    required this.onEventSelect,
  });

  @override
  State<InfoSheet> createState() => _InfoSheetState();
}

class _InfoSheetState extends State<InfoSheet> {
  late InfoPanel _panel = widget.initialPanel;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 4,
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            spacing: 8,
            children: [
              for (final panel in InfoPanel.values)
                _TabButton(label: panel.label, selected: panel == _panel, onTap: () => setState(() => _panel = panel)),
            ],
          ),
        ),
        const Divider(height: 20, color: Colors.white12),
        Expanded(
          child: IndexedStack(
            index: _panel.index,
            children: [
              PlanetInfoPanel(planet: widget.home.selectedPlanet),
              TimelinePanel(onEventSelect: widget.onEventSelect),
              QuizPanel(controller: widget.quiz),
              ApodPanel(controller: widget.apod),
              ChatPanel(controller: widget.chat, selectedPlanetName: widget.home.selectedPlanet.name),
            ],
          ),
        ),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.25) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? AppColors.primary : Colors.white24),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white70,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

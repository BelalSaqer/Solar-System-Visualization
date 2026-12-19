import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/historical_event.dart';
import '../state/apod_controller.dart';
import '../state/chat_controller.dart';
import '../state/home_controller.dart';
import '../state/quiz_controller.dart';
import '../theme/layout.dart';
import 'apod_panel.dart';
import 'chat_panel.dart';
import 'planet_info_panel.dart';
import 'quiz_panel.dart';
import 'sheet_header.dart';
import 'timeline_panel.dart';

enum InfoPanel {
  planet(Icons.public),
  timeline(Icons.timeline),
  quiz(Icons.quiz_outlined),
  today(Icons.photo_camera_outlined),
  chat(Icons.chat_bubble_outline);

  final IconData icon;

  const InfoPanel(this.icon);

  String label(AppLocalizations l10n) => switch (this) {
    planet => l10n.tabPlanet,
    timeline => l10n.tabTimeline,
    quiz => l10n.tabQuiz,
    today => l10n.tabToday,
    chat => l10n.tabChat,
  };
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
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _InfoSheet(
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
  );
}

class _InfoSheet extends StatefulWidget {
  final InfoPanel initialPanel;
  final HomeController home;
  final QuizController quiz;
  final ChatController chat;
  final ApodController apod;
  final ValueChanged<HistoricalEvent> onEventSelect;

  const _InfoSheet({
    required this.initialPanel,
    required this.home,
    required this.quiz,
    required this.chat,
    required this.apod,
    required this.onEventSelect,
  });

  @override
  State<_InfoSheet> createState() => _InfoSheetState();
}

class _InfoSheetState extends State<_InfoSheet> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(
    length: InfoPanel.values.length,
    initialIndex: widget.initialPanel.index,
    vsync: this,
  );
  final _sheet = DraggableScrollableController();

  /// Only the visible panel scrolls with the sheet. The others wait on a
  /// controller of their own, which keeps their position.
  final _hiddenScroll = [for (final _ in InfoPanel.values) ScrollController()];

  /// A panel is built when it is first opened, so that opening one doesn't make
  /// the others load their data.
  late final _visited = {widget.initialPanel};

  bool _keyboardOpen = false;

  InfoPanel get _panel => InfoPanel.values[_tabs.index];

  @override
  void initState() {
    super.initState();
    _tabs.addListener(() => setState(() => _visited.add(_panel)));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    if (keyboardOpen && !_keyboardOpen) WidgetsBinding.instance.addPostFrameCallback((_) => _expand());
    _keyboardOpen = keyboardOpen;
  }

  @override
  void dispose() {
    _tabs.dispose();
    _sheet.dispose();
    for (final controller in _hiddenScroll) {
      controller.dispose();
    }
    super.dispose();
  }

  /// The sheet moves to its largest size for 1, and closes for 0.
  void _moveTo(double size) {
    if (!_sheet.isAttached) return;
    unawaited(_sheet.animateTo(size, duration: const Duration(milliseconds: 200), curve: Curves.easeOut));
  }

  void _expand() => _moveTo(1);

  void _drag(DragUpdateDetails details) {
    if (!_sheet.isAttached) return;
    _sheet.jumpTo((_sheet.size - _sheet.pixelsToSize(details.delta.dy)).clamp(0, 1));
  }

  void _endDrag(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() > 700) _moveTo(velocity > 0 ? 0 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final isShort = isShortScreen(screen);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DraggableScrollableSheet(
        controller: _sheet,
        initialChildSize: isShort
            ? 1
            : hasSidebar(screen)
            ? 0.82
            : 0.65,
        minChildSize: isShort ? 0.6 : 0.4,
        maxChildSize: isShort ? 1 : 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            SheetHeader(
              tabs: _tabs,
              labels: [for (final panel in InfoPanel.values) panel.label(context.l10n)],
              onDragUpdate: _drag,
              onDragEnd: _endDrag,
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: IndexedStack(
                  index: _tabs.index,
                  children: [
                    for (final panel in InfoPanel.values)
                      if (_visited.contains(panel))
                        // The panels' scroll views pick this controller up by themselves.
                        PrimaryScrollController(
                          controller: panel == _panel ? scrollController : _hiddenScroll[panel.index],
                          automaticallyInheritForPlatforms: {...TargetPlatform.values},
                          // Follows the selected planet, which keys or a wide screen can change.
                          child: ListenableBuilder(
                            listenable: widget.home,
                            builder: (context, _) => _buildPanel(panel),
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPanel(InfoPanel panel) => switch (panel) {
    InfoPanel.planet => PlanetInfoPanel(planet: widget.home.selectedPlanet),
    InfoPanel.timeline => TimelinePanel(onEventSelect: widget.onEventSelect),
    InfoPanel.quiz => QuizPanel(controller: widget.quiz),
    InfoPanel.today => ApodPanel(controller: widget.apod),
    InfoPanel.chat => ChatPanel(controller: widget.chat, selectedPlanet: widget.home.selectedPlanet.name),
  };
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/planets_data.dart';
import '../data/quiz_data.dart';
import '../models/historical_event.dart';
import '../services/apod_service.dart';
import '../services/chat_service.dart';
import '../services/preferences_store.dart';
import '../state/apod_controller.dart';
import '../state/chat_controller.dart';
import '../state/home_controller.dart';
import '../state/quiz_controller.dart';
import '../theme/app_theme.dart';
import '../utils/external_link.dart';
import '../widgets/controls_bar.dart';
import '../widgets/info_sheet.dart';
import '../widgets/panel_buttons.dart';
import '../widgets/solar_system_view.dart';
import '../widgets/timeline_sidebar.dart';

/// Above this width the timeline has its own place beside the solar system.
const double wideLayoutWidth = 900;

class HomeScreen extends StatefulWidget {
  final ApodService apodService;
  final ApodService savedApodService;
  final ChatService chatService;
  final PreferencesStore preferences;

  const HomeScreen({
    super.key,
    required this.apodService,
    required this.savedApodService,
    required this.chatService,
    required this.preferences,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final _home = HomeController(planets: planets, preferences: widget.preferences);
  late final _quiz = QuizController(questions: quizQuestions, preferences: widget.preferences);
  late final _chat = ChatController(widget.chatService);
  late final _apod = ApodController(widget.apodService, saved: widget.savedApodService);

  @override
  void initState() {
    super.initState();
    unawaited(_home.restoreLastPlanet());
  }

  @override
  void dispose() {
    _home.dispose();
    _quiz.dispose();
    _chat.dispose();
    _apod.dispose();
    super.dispose();
  }

  void _selectEvent(HistoricalEvent event) {
    _home.selectEvent(event);
    final planet = event.relatedPlanet;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('${event.title} (${event.date})${planet == null ? '' : ': flying to $planet'}'),
          action: SnackBarAction(
            label: 'Learn More',
            textColor: AppColors.accent,
            onPressed: () => openExternalUrl(context, event.wikipediaUrl),
          ),
        ),
      );
  }

  void _openPanel(InfoPanel panel) {
    unawaited(
      showInfoSheet(
        context,
        initialPanel: panel,
        home: _home,
        quiz: _quiz,
        chat: _chat,
        apod: _apod,
        onEventSelect: _selectEvent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width > wideLayoutWidth;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _home,
          builder: (context, _) {
            final scene = _buildScene();
            if (!isWide) return scene;
            return Row(
              children: [
                Expanded(child: scene),
                TimelineSidebar(selectedEvent: _home.selectedEvent, onEventSelect: _selectEvent),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildScene() {
    return Stack(
      children: [
        Positioned.fill(
          child: SolarSystemView(
            planets: planets,
            selectedPlanet: _home.selectedPlanet,
            onSelectPlanet: _home.selectPlanet,
            orbiting: _home.orbiting,
            cameraRequest: _home.cameraRequest,
          ),
        ),
        Positioned(
          top: 16,
          left: 0,
          right: 0,
          child: Center(
            child: ControlsBar(orbiting: _home.orbiting, onToggleOrbiting: _home.toggleOrbiting),
          ),
        ),
        Positioned(left: 8, right: 8, bottom: 16, child: PanelButtons(onOpen: _openPanel)),
      ],
    );
  }
}

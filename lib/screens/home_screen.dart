import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/planets_data.dart';
import '../data/quiz_data.dart';
import '../l10n/l10n.dart';
import '../models/historical_event.dart';
import '../services/apod_service.dart';
import '../services/chat_service.dart';
import '../services/preferences_store.dart';
import '../services/translation_service.dart';
import '../state/apod_controller.dart';
import '../state/chat_controller.dart';
import '../state/home_controller.dart';
import '../state/language_controller.dart';
import '../state/quiz_controller.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../utils/external_link.dart';
import '../widgets/controls_bar.dart';
import '../widgets/info_sheet.dart';
import '../widgets/panel_buttons.dart';
import '../widgets/solar_system_view.dart';
import '../widgets/timeline_sidebar.dart';

class HomeScreen extends StatefulWidget {
  final ApodService apodService;
  final ApodService savedApodService;
  final ChatService chatService;
  final TranslationService translationService;
  final PreferencesStore preferences;
  final LanguageController language;

  const HomeScreen({
    super.key,
    required this.apodService,
    required this.savedApodService,
    required this.chatService,
    required this.translationService,
    required this.preferences,
    required this.language,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final _home = HomeController(planets: planets, preferences: widget.preferences);
  late final _quiz = QuizController(questions: quizQuestions, preferences: widget.preferences);
  late final _chat = ChatController(widget.chatService);
  late final _apod = ApodController(
    widget.apodService,
    saved: widget.savedApodService,
    translations: widget.translationService,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_home.restoreLastPlanet());
  }

  bool _motionChecked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Who asked the system for less motion sees the planets standing still until Play.
    if (!_motionChecked) {
      _motionChecked = true;
      if (MediaQuery.disableAnimationsOf(context)) _home.pause();
    }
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
    final l10n = context.l10n;
    final text = l10n.content.events[event.id]!;
    final planet = event.relatedPlanet;
    final screen = MediaQuery.sizeOf(context);
    final sceneWidth = screen.width - (hasSidebar(screen) ? TimelineSidebar.width : 0);
    // People who use a screen reader need more time, so they close it themselves.
    final persist = MediaQuery.accessibleNavigationOf(context);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            planet == null
                ? l10n.eventWithYear(text.title, event.date)
                : l10n.eventFlyingTo(text.title, event.date, l10n.content.planetName(planet)),
          ),
          // Narrow enough to leave the zoom buttons at the edge free.
          width: min(560, sceneWidth - 2 * 64),
          // A snackbar with an action stays forever unless told otherwise.
          persist: persist,
          showCloseIcon: persist,
          action: SnackBarAction(label: l10n.learnMore, onPressed: () => openExternalUrl(context, text.wikipediaUrl)),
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
    final showSidebar = hasSidebar(MediaQuery.sizeOf(context));
    // The sidebar is on the right, or on the left in Arabic.
    final rightToLeft = Directionality.of(context) == TextDirection.rtl;
    return Material(
      color: AppColors.background,
      child: ListenableBuilder(
        listenable: _home,
        // Two groups, or the Tab key would jump between buttons and events at the same height.
        builder: (context, _) => Row(
          children: [
            Expanded(
              child: FocusTraversalGroup(
                child: MediaQuery.removePadding(
                  context: context,
                  removeLeft: showSidebar && rightToLeft,
                  removeRight: showSidebar && !rightToLeft,
                  child: _buildScene(withTimelineButton: !showSidebar),
                ),
              ),
            ),
            if (showSidebar)
              FocusTraversalGroup(
                child: SafeArea(
                  left: rightToLeft,
                  right: !rightToLeft,
                  child: TimelineSidebar(selectedEvent: _home.selectedEvent, onEventSelect: _selectEvent),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildScene({required bool withTimelineButton}) {
    final isShort = isShortScreen(MediaQuery.sizeOf(context));
    final gap = isShort ? 8.0 : 16.0;
    return Scaffold(
      // The sheets make room for the keyboard themselves.
      resizeToAvoidBottomInset: false,
      // The scene runs on behind the buttons, and snackbars appear above them.
      extendBody: true,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(8, 0, 8, gap),
          child: PanelButtons(
            panels: [
              for (final panel in InfoPanel.values)
                if (panel != InfoPanel.timeline || withTimelineButton) panel,
            ],
            onOpen: _openPanel,
          ),
        ),
      ),
      body: Builder(
        builder: (context) {
          // With extendBody, the bottom padding is the height of the buttons.
          final padding = MediaQuery.paddingOf(context);
          return Stack(
            children: [
              Positioned.fill(
                child: SolarSystemView(
                  planets: planets,
                  selectedPlanet: _home.selectedPlanet,
                  onSelectPlanet: _home.selectPlanet,
                  orbiting: _home.orbiting,
                  cameraRequest: _home.cameraRequest,
                  // On a short screen the controls only take a corner.
                  obscured: isShort ? padding : padding.copyWith(top: padding.top + gap + ControlsBar.height),
                ),
              ),
              Positioned.fill(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.all(gap),
                    child: Align(
                      alignment: isShort ? AlignmentDirectional.topStart : Alignment.topCenter,
                      child: ControlsBar(
                        orbiting: _home.orbiting,
                        onToggleOrbiting: _home.toggleOrbiting,
                        language: widget.language,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

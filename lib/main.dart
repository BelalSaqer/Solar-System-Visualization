import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'l10n/l10n.dart';
import 'platform/visit_language.dart';
import 'screens/home_screen.dart';
import 'services/apod_service.dart';
import 'services/chat_service.dart';
import 'services/preferences_store.dart';
import 'services/saved_apod_service.dart';
import 'services/translation_service.dart';
import 'state/language_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/credits_dialog.dart';

Future<void> main() async {
  // First, before Flutter tidies the address.
  final (:address, :visit) = captureVisitLanguage();
  WidgetsFlutterBinding.ensureInitialized();
  registerLicences();
  final preferences = DevicePreferencesStore();
  // Settled before the first frame, so the language never changes in front of people.
  final language = await LanguageController.open(
    address: address,
    visit: visit,
    device: WidgetsBinding.instance.platformDispatcher.locale.languageCode,
    preferences: preferences,
    prepare: (language) => prepareLanguage(Locale(language.code)),
    endVisit: endVisitLanguage,
  );
  void tellPage() => setPageLanguage(language.current.code);
  language.addListener(tellPage);
  tellPage();

  final client = http.Client();
  runApp(
    SolarSystemApp(
      language: language,
      apodService: NasaApodService(client),
      savedApodService: const SavedApodService(),
      chatService: WorkerChatService(client),
      translationService: WorkerTranslationService(client),
      preferences: preferences,
    ),
  );
}

class SolarSystemApp extends StatelessWidget {
  final LanguageController language;
  final ApodService apodService;
  final ApodService savedApodService;
  final ChatService chatService;
  final TranslationService translationService;
  final PreferencesStore preferences;

  const SolarSystemApp({
    super.key,
    required this.language,
    required this.apodService,
    required this.savedApodService,
    required this.chatService,
    required this.translationService,
    required this.preferences,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: language,
      builder: (context, _) {
        final locale = Locale(language.current.code);
        return MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: localizationsDelegatesFor(locale),
          onGenerateTitle: (context) => context.l10n.appName,
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(locale),
          // Halfway between two languages, the new one would be drawn in the old font.
          themeAnimationStyle: AnimationStyle.noAnimation,
          home: HomeScreen(
            apodService: apodService,
            savedApodService: savedApodService,
            chatService: chatService,
            translationService: translationService,
            preferences: preferences,
            language: language,
          ),
        );
      },
    );
  }
}

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'l10n/l10n.dart';
import 'screens/home_screen.dart';
import 'services/apod_service.dart';
import 'services/chat_service.dart';
import 'services/preferences_store.dart';
import 'services/saved_apod_service.dart';
import 'theme/app_theme.dart';
import 'widgets/credits_dialog.dart';

/// Arabic has no switch yet. To look at it: `--dart-define=APP_LANGUAGE=ar`.
const _locale = Locale(String.fromEnvironment('APP_LANGUAGE', defaultValue: 'en'));

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerLicences();
  await prepareLanguage(_locale);
  final client = http.Client();
  runApp(
    SolarSystemApp(
      locale: _locale,
      apodService: NasaApodService(client),
      savedApodService: const SavedApodService(),
      chatService: WorkerChatService(client),
      preferences: DevicePreferencesStore(),
    ),
  );
}

class SolarSystemApp extends StatelessWidget {
  /// [prepareLanguage] must have loaded it.
  final Locale locale;
  final ApodService apodService;
  final ApodService savedApodService;
  final ChatService chatService;
  final PreferencesStore preferences;

  const SolarSystemApp({
    super.key,
    required this.locale,
    required this.apodService,
    required this.savedApodService,
    required this.chatService,
    required this.preferences,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: localizationsDelegatesFor(locale),
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(locale),
      home: HomeScreen(
        apodService: apodService,
        savedApodService: savedApodService,
        chatService: chatService,
        preferences: preferences,
      ),
    );
  }
}

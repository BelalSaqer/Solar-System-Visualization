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

void main() {
  registerTextureLicence();
  final client = http.Client();
  runApp(
    SolarSystemApp(
      apodService: NasaApodService(client),
      savedApodService: const SavedApodService(),
      chatService: WorkerChatService(client),
      preferences: DevicePreferencesStore(),
    ),
  );
}

class SolarSystemApp extends StatelessWidget {
  final ApodService apodService;
  final ApodService savedApodService;
  final ChatService chatService;
  final PreferencesStore preferences;

  const SolarSystemApp({
    super.key,
    required this.apodService,
    required this.savedApodService,
    required this.chatService,
    required this.preferences,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Arabic joins when its layout, font and language switch are ready.
      supportedLocales: const [Locale('en')],
      localizationsDelegates: appLocalizationsDelegates,
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: HomeScreen(
        apodService: apodService,
        savedApodService: savedApodService,
        chatService: chatService,
        preferences: preferences,
      ),
    );
  }
}

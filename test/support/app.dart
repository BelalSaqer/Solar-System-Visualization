import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/data/planets_data.dart';
import 'package:solar_system_flutter/data/quiz_data.dart';
import 'package:solar_system_flutter/l10n/l10n.dart';
import 'package:solar_system_flutter/main.dart';
import 'package:solar_system_flutter/models/app_language.dart';
import 'package:solar_system_flutter/models/historical_event.dart';
import 'package:solar_system_flutter/services/apod_service.dart';
import 'package:solar_system_flutter/services/chat_service.dart';
import 'package:solar_system_flutter/services/preferences_store.dart';
import 'package:solar_system_flutter/services/translation_service.dart';
import 'package:solar_system_flutter/state/apod_controller.dart';
import 'package:solar_system_flutter/state/chat_controller.dart';
import 'package:solar_system_flutter/state/home_controller.dart';
import 'package:solar_system_flutter/state/language_controller.dart';
import 'package:solar_system_flutter/state/quiz_controller.dart';
import 'package:solar_system_flutter/theme/app_theme.dart';
import 'package:solar_system_flutter/widgets/info_sheet.dart';

import 'fakes.dart';

const phone = Size(390, 844);
const phoneSideways = Size(844, 390);
const desktop = Size(1440, 900);

/// The narrowest screen in use: a folding phone, closed.
const foldClosed = Size(280, 653);
const allScreens = [foldClosed, phone, phoneSideways, desktop];

void useScreen(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// The solar system never stops moving, so use pump and never pumpAndSettle.
Future<void> pumpApp(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  LanguageController? language,
  ApodService? apod,
  ChatService? chat,
  PreferencesStore? preferences,
}) async {
  final store = preferences ?? FakePreferences();
  final controller =
      language ??
      LanguageController(
        AppLanguage.fromCode(locale.languageCode)!,
        preferences: store,
        prepare: (_) async {},
        endVisit: () {},
      );
  if (language == null) addTearDown(controller.dispose);
  await tester.pumpWidget(
    SolarSystemApp(
      language: controller,
      apodService: apod ?? FakeApodService.failing(),
      savedApodService: FakeApodService.failing(),
      chatService: chat ?? FakeChatService(),
      translationService: FakeTranslationService.failing(),
      preferences: store,
    ),
  );
  await tester.pump();
}

/// A panel without the solar system behind it.
Widget inApp(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: localizationsDelegatesFor(locale),
  theme: buildAppTheme(locale),
  home: Scaffold(body: child),
);

/// What the sheet shows. The same controllers are used each time it opens.
class SheetHarness {
  final FakeApodService apodService;
  final home = HomeController(planets: planets, preferences: FakePreferences());
  final quiz = QuizController(questions: quizQuestions, preferences: FakePreferences());
  final ChatController chat;
  final ApodController apod;
  final selectedEvents = <HistoricalEvent>[];

  SheetHarness._(this.apodService, ApodService saved, ChatService chatService, TranslationService translations)
    : chat = ChatController(chatService),
      apod = ApodController(apodService, saved: saved, translations: translations);

  factory SheetHarness({
    FakeApodService? apod,
    ApodService? saved,
    ChatService? chat,
    TranslationService? translations,
  }) {
    final harness = SheetHarness._(
      apod ?? FakeApodService.failing(),
      saved ?? FakeApodService.failing(),
      chat ?? FakeChatService(),
      translations ?? FakeTranslationService.failing(),
    );
    addTearDown(() {
      harness.home.dispose();
      harness.quiz.dispose();
      harness.chat.dispose();
      harness.apod.dispose();
    });
    return harness;
  }

  Future<void> open(WidgetTester tester, InfoPanel panel, {Locale locale = const Locale('en')}) async {
    await tester.pumpWidget(inApp(const SizedBox.expand(), locale: locale));
    unawaited(
      showInfoSheet(
        tester.element(find.byType(SizedBox).first),
        initialPanel: panel,
        home: home,
        quiz: quiz,
        chat: chat,
        apod: apod,
        onEventSelect: selectedEvents.add,
      ),
    );
    await tester.pumpAndSettle();
  }
}

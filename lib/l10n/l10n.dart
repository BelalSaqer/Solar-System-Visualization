import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:material_ui/material_ui.dart';

import '../data/content_en.dart';
import '../models/app_content.dart';
import '../models/app_message.dart';
import '../models/historical_event.dart';
import '../theme/arabic_font.dart';
import 'app_localizations.dart';
import 'app_localizations_en.dart';
import 'arabic.dart' deferred as arabic;

export 'app_localizations.dart';

/// Loads what a language needs beyond the app itself: for Arabic its texts and
/// font. Wait for it before showing the language. Throws if the download fails,
/// and can then be tried again.
Future<void> prepareLanguage(Locale locale) async {
  if (_isArabic(locale)) await Future.wait([arabic.loadLibrary(), loadArabicFont()]);
}

bool _isArabic(Locale locale) => locale.languageCode == 'ar';

/// The app's texts in a language that [prepareLanguage] has loaded.
AppLocalizations textsIn(Locale locale) => _isArabic(locale) ? arabic.texts : AppLocalizationsEn();

/// For `MaterialApp`: this app's texts, and Flutter's own, which are in English
/// when none are given. [prepareLanguage] must have loaded the language.
List<LocalizationsDelegate<Object?>> localizationsDelegatesFor(Locale locale) => [
  const _TextsDelegate(),
  if (_isArabic(locale)) ...arabic.flutterDelegates,
];

class _TextsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _TextsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.contains(Locale(locale.languageCode));

  @override
  Future<AppLocalizations> load(Locale locale) => SynchronousFuture(textsIn(locale));

  @override
  bool shouldReload(_TextsDelegate old) => false;
}

extension L10nContext on BuildContext {
  /// The app's texts in the language of this part of the tree.
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// The texts about planets, quiz and timeline in the same language.
  AppContent get content => l10n.content;
}

/// Texts for values that the app keeps as numbers or codes.
extension DisplayText on AppLocalizations {
  AppContent get content => localeName == 'ar' ? arabic.contentAr : contentEn;

  /// For example "11 December 2026".
  String longDate(DateTime date) => '${date.day} ${content.months[date.month - 1]} ${date.year}';

  String eventTypeName(HistoricalEventType type) => switch (type) {
    HistoricalEventType.discovery => typeDiscovery,
    HistoricalEventType.mission => typeMission,
    HistoricalEventType.observation => typeObservation,
    HistoricalEventType.theory => typeTheory,
  };

  String messageText(AppMessage message) {
    final AppMessage(:code, :value) = message;
    return switch (code) {
      MessageCode.nasaBusy => messageNasaBusy,
      MessageCode.nasaProblem => messageNasaProblem,
      MessageCode.nasaRefused => messageNasaRefused(value),
      MessageCode.nasaUnreachable => messageNasaUnreachable,
      MessageCode.nasaTimeout => messageNasaTimeout,
      MessageCode.nasaUnreadable => messageNasaUnreadable,
      MessageCode.nasaEmpty => messageNasaEmpty,
      MessageCode.savedPictureFailed => messageSavedPictureFailed,
      MessageCode.chatUnreachable => messageChatUnreachable,
      MessageCode.chatUnavailable => messageChatUnavailable(value),
      MessageCode.chatNoReply => messageChatNoReply,
      MessageCode.chatVisitorLimit => messageChatVisitorLimit,
      MessageCode.chatVisitorDailyLimit => messageChatVisitorDailyLimit,
      MessageCode.chatDailyLimit => messageChatDailyLimit,
      MessageCode.chatTooLong => messageChatTooLong,
      MessageCode.chatProblem => messageChatProblem,
      MessageCode.translationUnavailable => messageTranslationUnavailable,
      MessageCode.fromWorker => localeName == 'en' ? value : messageChatProblem,
    };
  }
}

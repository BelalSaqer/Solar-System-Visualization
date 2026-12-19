import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../data/content_ar.dart';
import '../data/content_en.dart';
import '../models/app_content.dart';
import '../models/app_message.dart';
import '../models/historical_event.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

/// For `MaterialApp`: this app's texts, and Flutter's own.
const appLocalizationsDelegates = <LocalizationsDelegate<Object?>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension L10nContext on BuildContext {
  /// The app's texts in the language of this part of the tree.
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// The texts about planets, quiz and timeline in the same language.
  AppContent get content => l10n.content;
}

/// Texts for values that the app keeps as numbers or codes.
extension DisplayText on AppLocalizations {
  AppContent get content => localeName == 'ar' ? contentAr : contentEn;

  /// For example "11 December 2026". The digits are 0-9 in Arabic too, like all
  /// other numbers in the app.
  String longDate(DateTime date) => (DateFormat('d MMMM y', localeName)..useNativeDigits = false).format(date);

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
      MessageCode.fromWorker => value,
    };
  }
}

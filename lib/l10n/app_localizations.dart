// ignore_for_file: deprecated_member_use, text_direction_code_point_in_literal, text_direction_code_point_in_comment
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart' deferred as app_localizations_ar;
import 'app_localizations_en.dart' deferred as app_localizations_en;

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar'), Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Solar System Visualization'**
  String get appName;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open that link.'**
  String get linkFailed;

  /// No description provided for @solarSystem.
  ///
  /// In en, this message translates to:
  /// **'Solar system'**
  String get solarSystem;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// No description provided for @showWholeSystem.
  ///
  /// In en, this message translates to:
  /// **'Show the whole system'**
  String get showWholeSystem;

  /// No description provided for @tabPlanet.
  ///
  /// In en, this message translates to:
  /// **'Planet Info'**
  String get tabPlanet;

  /// No description provided for @tabTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get tabTimeline;

  /// No description provided for @tabQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get tabQuiz;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabChat.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get tabChat;

  /// No description provided for @quickFacts.
  ///
  /// In en, this message translates to:
  /// **'Quick Facts'**
  String get quickFacts;

  /// No description provided for @distanceFromSun.
  ///
  /// In en, this message translates to:
  /// **'Distance from Sun'**
  String get distanceFromSun;

  /// No description provided for @orbitalPeriod.
  ///
  /// In en, this message translates to:
  /// **'Orbital period'**
  String get orbitalPeriod;

  /// No description provided for @surfaceTemperature.
  ///
  /// In en, this message translates to:
  /// **'Surface temperature'**
  String get surfaceTemperature;

  /// No description provided for @averageTemperature.
  ///
  /// In en, this message translates to:
  /// **'Average temperature'**
  String get averageTemperature;

  /// No description provided for @diameter.
  ///
  /// In en, this message translates to:
  /// **'Diameter'**
  String get diameter;

  /// No description provided for @planetDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get planetDescription;

  /// No description provided for @funFacts.
  ///
  /// In en, this message translates to:
  /// **'Fun Facts'**
  String get funFacts;

  /// No description provided for @learnMoreOnWikipedia.
  ///
  /// In en, this message translates to:
  /// **'Learn More on Wikipedia'**
  String get learnMoreOnWikipedia;

  /// No description provided for @kilometers.
  ///
  /// In en, this message translates to:
  /// **'{number} km'**
  String kilometers(String number);

  /// No description provided for @millionKilometers.
  ///
  /// In en, this message translates to:
  /// **'{number} million km'**
  String millionKilometers(String number);

  /// No description provided for @billionKilometers.
  ///
  /// In en, this message translates to:
  /// **'{number} billion km'**
  String billionKilometers(String number);

  /// No description provided for @degreesCelsius.
  ///
  /// In en, this message translates to:
  /// **'{number}°C'**
  String degreesCelsius(String number);

  /// days is count, written with separators.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{days} Earth days}}'**
  String earthDays(num count, String days);

  /// No description provided for @timelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Astronomical Timeline'**
  String get timelineTitle;

  /// No description provided for @typeDiscovery.
  ///
  /// In en, this message translates to:
  /// **'Discovery'**
  String get typeDiscovery;

  /// No description provided for @typeMission.
  ///
  /// In en, this message translates to:
  /// **'Mission'**
  String get typeMission;

  /// No description provided for @typeObservation.
  ///
  /// In en, this message translates to:
  /// **'Observation'**
  String get typeObservation;

  /// No description provided for @typeTheory.
  ///
  /// In en, this message translates to:
  /// **'Theory'**
  String get typeTheory;

  /// No description provided for @selectedEvent.
  ///
  /// In en, this message translates to:
  /// **'Selected Event:'**
  String get selectedEvent;

  /// No description provided for @eventWithYear.
  ///
  /// In en, this message translates to:
  /// **'{title} ({year})'**
  String eventWithYear(String title, String year);

  /// No description provided for @eventFlyingTo.
  ///
  /// In en, this message translates to:
  /// **'{title} ({year}): flying to {planet}'**
  String eventFlyingTo(String title, String year, String planet);

  /// No description provided for @learnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn More'**
  String get learnMore;

  /// No description provided for @quizTitle.
  ///
  /// In en, this message translates to:
  /// **'Solar System Quiz'**
  String get quizTitle;

  /// No description provided for @quizProgress.
  ///
  /// In en, this message translates to:
  /// **'Quiz progress'**
  String get quizProgress;

  /// No description provided for @questionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {number} of {total}'**
  String questionOf(int number, int total);

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @correctAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct answer:'**
  String get correctAnswerLabel;

  /// No description provided for @yourWrongAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Your answer, wrong:'**
  String get yourWrongAnswerLabel;

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correct;

  /// No description provided for @notQuite.
  ///
  /// In en, this message translates to:
  /// **'Not quite: the answer is {answer}'**
  String notQuite(String answer);

  /// No description provided for @quizComplete.
  ///
  /// In en, this message translates to:
  /// **'Quiz Complete!'**
  String get quizComplete;

  /// No description provided for @yourScore.
  ///
  /// In en, this message translates to:
  /// **'Your score: {score} out of {total}'**
  String yourScore(int score, int total);

  /// No description provided for @bestScore.
  ///
  /// In en, this message translates to:
  /// **'Best score: {score} out of {total}'**
  String bestScore(int score, int total);

  /// No description provided for @bestScoreYet.
  ///
  /// In en, this message translates to:
  /// **'That\'s your best score yet!'**
  String get bestScoreYet;

  /// No description provided for @scorePerfect.
  ///
  /// In en, this message translates to:
  /// **'Perfect score! You\'re a solar system expert!'**
  String get scorePerfect;

  /// No description provided for @scoreGood.
  ///
  /// In en, this message translates to:
  /// **'Good job! Keep learning about our solar system!'**
  String get scoreGood;

  /// No description provided for @scoreLow.
  ///
  /// In en, this message translates to:
  /// **'Keep exploring and learning about our solar system!'**
  String get scoreLow;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @reviewAnswers.
  ///
  /// In en, this message translates to:
  /// **'Review Your Answers'**
  String get reviewAnswers;

  /// No description provided for @correctLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct:'**
  String get correctLabel;

  /// No description provided for @wrongLabel.
  ///
  /// In en, this message translates to:
  /// **'Wrong:'**
  String get wrongLabel;

  /// No description provided for @yourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer: {answer}'**
  String yourAnswer(String answer);

  /// No description provided for @correctAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer: {answer}'**
  String correctAnswer(String answer);

  /// No description provided for @apodTitle.
  ///
  /// In en, this message translates to:
  /// **'Astronomy Picture of the Day'**
  String get apodTitle;

  /// No description provided for @apodLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading today\'s picture'**
  String get apodLoading;

  /// No description provided for @apodPictureLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the picture'**
  String get apodPictureLoading;

  /// No description provided for @apodNoPicture.
  ///
  /// In en, this message translates to:
  /// **'There is no picture to show here today.'**
  String get apodNoPicture;

  /// No description provided for @apodVideo.
  ///
  /// In en, this message translates to:
  /// **'Today\'s entry is a video: watch it on NASA\'s site.'**
  String get apodVideo;

  /// No description provided for @apodCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit: {name}'**
  String apodCredit(String name);

  /// No description provided for @apodCopyright.
  ///
  /// In en, this message translates to:
  /// **'Copyright: {name}'**
  String apodCopyright(String name);

  /// No description provided for @apodPictureFailed.
  ///
  /// In en, this message translates to:
  /// **'The picture could not be loaded.'**
  String get apodPictureFailed;

  /// No description provided for @apodItShows.
  ///
  /// In en, this message translates to:
  /// **'It shows: {description}'**
  String apodItShows(String description);

  /// No description provided for @apodSavedNotice.
  ///
  /// In en, this message translates to:
  /// **'Showing a saved picture; NASA\'s service is unavailable'**
  String get apodSavedNotice;

  /// No description provided for @tryingAgain.
  ///
  /// In en, this message translates to:
  /// **'Trying again…'**
  String get tryingAgain;

  /// No description provided for @viewOnNasa.
  ///
  /// In en, this message translates to:
  /// **'View on NASA\'s site'**
  String get viewOnNasa;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask the Astronomy Assistant'**
  String get chatTitle;

  /// No description provided for @chatIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask me anything about {planet}, or space in general.'**
  String chatIntro(String planet);

  /// No description provided for @chatDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Answers come from an AI model and can be wrong.'**
  String get chatDisclaimer;

  /// No description provided for @chatHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about space'**
  String get chatHint;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @chatTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long: {length} of {max} characters'**
  String chatTooLong(int length, int max);

  /// No description provided for @chatLength.
  ///
  /// In en, this message translates to:
  /// **'{length} of {max}'**
  String chatLength(int length, int max);

  /// No description provided for @chatYou.
  ///
  /// In en, this message translates to:
  /// **'You:'**
  String get chatYou;

  /// No description provided for @chatAssistant.
  ///
  /// In en, this message translates to:
  /// **'Assistant:'**
  String get chatAssistant;

  /// No description provided for @chatTyping.
  ///
  /// In en, this message translates to:
  /// **'The assistant is typing'**
  String get chatTyping;

  /// No description provided for @aboutAndCredits.
  ///
  /// In en, this message translates to:
  /// **'About and credits'**
  String get aboutAndCredits;

  /// No description provided for @creditsAuthor.
  ///
  /// In en, this message translates to:
  /// **'Solar System Visualization, by Belal Saqer.'**
  String get creditsAuthor;

  /// No description provided for @creditsScale.
  ///
  /// In en, this message translates to:
  /// **'Sizes, distances and speeds are not to scale: at true scale most planets would be too small to see.'**
  String get creditsScale;

  /// No description provided for @creditsTextures.
  ///
  /// In en, this message translates to:
  /// **'Sun, planet, Moon and asteroid images: Solar System Scope, CC BY 4.0, resized. The surfaces of Pluto and the asteroids are invented.'**
  String get creditsTextures;

  /// No description provided for @creditsNasa.
  ///
  /// In en, this message translates to:
  /// **'Picture of the day: NASA, and the people credited with each picture. The picture shown when NASA is unavailable: \"Chasing the Moon\'s Shadow\", NASA.'**
  String get creditsNasa;

  /// No description provided for @allLicences.
  ///
  /// In en, this message translates to:
  /// **'All licences'**
  String get allLicences;

  /// No description provided for @messageNasaBusy.
  ///
  /// In en, this message translates to:
  /// **'NASA is getting too many requests right now. Please try again in a few minutes.'**
  String get messageNasaBusy;

  /// No description provided for @messageNasaProblem.
  ///
  /// In en, this message translates to:
  /// **'NASA\'s site has a problem right now. Please try again later.'**
  String get messageNasaProblem;

  /// No description provided for @messageNasaRefused.
  ///
  /// In en, this message translates to:
  /// **'NASA\'s site refused the request (HTTP {status}). Please try again later.'**
  String messageNasaRefused(String status);

  /// No description provided for @messageNasaUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach NASA\'s site. Check your connection and try again.'**
  String get messageNasaUnreachable;

  /// No description provided for @messageNasaTimeout.
  ///
  /// In en, this message translates to:
  /// **'NASA\'s site took too long to answer. Please try again.'**
  String get messageNasaTimeout;

  /// No description provided for @messageNasaUnreadable.
  ///
  /// In en, this message translates to:
  /// **'NASA\'s answer could not be read. Please try again later.'**
  String get messageNasaUnreadable;

  /// No description provided for @messageNasaEmpty.
  ///
  /// In en, this message translates to:
  /// **'NASA has no picture of the day right now. Please try again later.'**
  String get messageNasaEmpty;

  /// No description provided for @messageSavedPictureFailed.
  ///
  /// In en, this message translates to:
  /// **'The saved picture could not be loaded.'**
  String get messageSavedPictureFailed;

  /// No description provided for @messageChatUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the assistant. Check your connection and try again.'**
  String get messageChatUnreachable;

  /// No description provided for @messageChatUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The assistant is unavailable right now (HTTP {status}). Please try again later.'**
  String messageChatUnavailable(String status);

  /// No description provided for @messageChatNoReply.
  ///
  /// In en, this message translates to:
  /// **'The assistant didn\'t send back a reply. Please try again.'**
  String get messageChatNoReply;

  /// No description provided for @messageChatVisitorLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the chat limit for this hour. Please try again later.'**
  String get messageChatVisitorLimit;

  /// No description provided for @messageChatVisitorDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the chat limit for today. It resets at 00:00 UTC.'**
  String get messageChatVisitorDailyLimit;

  /// No description provided for @messageChatDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'The assistant has reached its free limit for today. It resets at 00:00 UTC.'**
  String get messageChatDailyLimit;

  /// No description provided for @messageChatTooLong.
  ///
  /// In en, this message translates to:
  /// **'The conversation is too long to send.'**
  String get messageChatTooLong;

  /// No description provided for @messageChatProblem.
  ///
  /// In en, this message translates to:
  /// **'The assistant is unavailable right now. Please try again later.'**
  String get messageChatProblem;

  /// No description provided for @messageTranslationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The translation is unavailable right now'**
  String get messageTranslationUnavailable;

  /// No description provided for @apodEnglishNote.
  ///
  /// In en, this message translates to:
  /// **'NASA\'s text is available only in English.'**
  String get apodEnglishNote;

  /// No description provided for @apodTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate into Arabic'**
  String get apodTranslate;

  /// No description provided for @apodTranslating.
  ///
  /// In en, this message translates to:
  /// **'Translating…'**
  String get apodTranslating;

  /// No description provided for @apodTranslationNote.
  ///
  /// In en, this message translates to:
  /// **'Machine translation, may contain errors'**
  String get apodTranslationNote;

  /// No description provided for @apodShowEnglish.
  ///
  /// In en, this message translates to:
  /// **'Show the English text'**
  String get apodShowEnglish;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageFailed.
  ///
  /// In en, this message translates to:
  /// **'The language could not be loaded. Check your connection and try again.'**
  String get languageFailed;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return lookupAppLocalizations(locale);
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

Future<AppLocalizations> lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return app_localizations_ar.loadLibrary().then((dynamic _) => app_localizations_ar.AppLocalizationsAr());
    case 'en':
      return app_localizations_en.loadLibrary().then((dynamic _) => app_localizations_en.AppLocalizationsEn());
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

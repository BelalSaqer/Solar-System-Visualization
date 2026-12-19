// ignore_for_file: deprecated_member_use, text_direction_code_point_in_literal, text_direction_code_point_in_comment

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Solar System Visualization';

  @override
  String get retry => 'Retry';

  @override
  String get close => 'Close';

  @override
  String get linkFailed => 'Couldn\'t open that link.';

  @override
  String get solarSystem => 'Solar system';

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Play';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get showWholeSystem => 'Show the whole system';

  @override
  String get tabPlanet => 'Planet Info';

  @override
  String get tabTimeline => 'Timeline';

  @override
  String get tabQuiz => 'Quiz';

  @override
  String get tabToday => 'Today';

  @override
  String get tabChat => 'Ask AI';

  @override
  String get quickFacts => 'Quick Facts';

  @override
  String get distanceFromSun => 'Distance from Sun';

  @override
  String get orbitalPeriod => 'Orbital period';

  @override
  String get surfaceTemperature => 'Surface temperature';

  @override
  String get averageTemperature => 'Average temperature';

  @override
  String get diameter => 'Diameter';

  @override
  String get planetDescription => 'Description';

  @override
  String get funFacts => 'Fun Facts';

  @override
  String get learnMoreOnWikipedia => 'Learn More on Wikipedia';

  @override
  String kilometers(String number) {
    return '$number km';
  }

  @override
  String millionKilometers(String number) {
    return '$number million km';
  }

  @override
  String billionKilometers(String number) {
    return '$number billion km';
  }

  @override
  String degreesCelsius(String number) {
    return '$number°C';
  }

  @override
  String earthDays(num count, String days) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$days Earth days');
    return '$_temp0';
  }

  @override
  String get timelineTitle => 'Astronomical Timeline';

  @override
  String get typeDiscovery => 'Discovery';

  @override
  String get typeMission => 'Mission';

  @override
  String get typeObservation => 'Observation';

  @override
  String get typeTheory => 'Theory';

  @override
  String get selectedEvent => 'Selected Event:';

  @override
  String eventWithYear(String title, String year) {
    return '$title ($year)';
  }

  @override
  String eventFlyingTo(String title, String year, String planet) {
    return '$title ($year): flying to $planet';
  }

  @override
  String get learnMore => 'Learn More';

  @override
  String get quizTitle => 'Solar System Quiz';

  @override
  String get quizProgress => 'Quiz progress';

  @override
  String questionOf(int number, int total) {
    return 'Question $number of $total';
  }

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get finish => 'Finish';

  @override
  String get correctAnswerLabel => 'Correct answer:';

  @override
  String get yourWrongAnswerLabel => 'Your answer, wrong:';

  @override
  String get correct => 'Correct';

  @override
  String notQuite(String answer) {
    return 'Not quite: the answer is $answer';
  }

  @override
  String get quizComplete => 'Quiz Complete!';

  @override
  String yourScore(int score, int total) {
    return 'Your score: $score out of $total';
  }

  @override
  String bestScore(int score, int total) {
    return 'Best score: $score out of $total';
  }

  @override
  String get bestScoreYet => 'That\'s your best score yet!';

  @override
  String get scorePerfect => 'Perfect score! You\'re a solar system expert!';

  @override
  String get scoreGood => 'Good job! Keep learning about our solar system!';

  @override
  String get scoreLow => 'Keep exploring and learning about our solar system!';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get reviewAnswers => 'Review Your Answers';

  @override
  String get correctLabel => 'Correct:';

  @override
  String get wrongLabel => 'Wrong:';

  @override
  String yourAnswer(String answer) {
    return 'Your answer: $answer';
  }

  @override
  String correctAnswer(String answer) {
    return 'Correct answer: $answer';
  }

  @override
  String get apodTitle => 'Astronomy Picture of the Day';

  @override
  String get apodLoading => 'Loading today\'s picture';

  @override
  String get apodPictureLoading => 'Loading the picture';

  @override
  String get apodNoPicture => 'There is no picture to show here today.';

  @override
  String get apodVideo => 'Today\'s entry is a video: watch it on NASA\'s site.';

  @override
  String apodCredit(String name) {
    return 'Credit: $name';
  }

  @override
  String apodCopyright(String name) {
    return 'Copyright: $name';
  }

  @override
  String get apodPictureFailed => 'The picture could not be loaded.';

  @override
  String apodItShows(String description) {
    return 'It shows: $description';
  }

  @override
  String get apodSavedNotice => 'Showing a saved picture; NASA\'s service is unavailable';

  @override
  String get tryingAgain => 'Trying again…';

  @override
  String get viewOnNasa => 'View on NASA\'s site';

  @override
  String get chatTitle => 'Ask the Astronomy Assistant';

  @override
  String chatIntro(String planet) {
    return 'Ask me anything about $planet, or space in general.';
  }

  @override
  String get chatDisclaimer => 'Answers come from an AI model and can be wrong.';

  @override
  String get chatHint => 'Ask about space';

  @override
  String get send => 'Send';

  @override
  String chatTooLong(int length, int max) {
    return 'Too long: $length of $max characters';
  }

  @override
  String chatLength(int length, int max) {
    return '$length of $max';
  }

  @override
  String get chatYou => 'You:';

  @override
  String get chatAssistant => 'Assistant:';

  @override
  String get chatTyping => 'The assistant is typing';

  @override
  String get aboutAndCredits => 'About and credits';

  @override
  String get creditsAuthor => 'Solar System Visualization, by Belal Saqer.';

  @override
  String get creditsScale =>
      'Sizes, distances and speeds are not to scale: at true scale most planets would be too small to see.';

  @override
  String get creditsTextures =>
      'Sun, planet, Moon and asteroid images: Solar System Scope, CC BY 4.0, resized. The surfaces of Pluto and the asteroids are invented.';

  @override
  String get creditsNasa =>
      'Picture of the day: NASA, and the people credited with each picture. The picture shown when NASA is unavailable: \"Chasing the Moon\'s Shadow\", NASA.';

  @override
  String get allLicences => 'All licences';

  @override
  String get messageNasaBusy => 'NASA is getting too many requests right now. Please try again in a few minutes.';

  @override
  String get messageNasaProblem => 'NASA\'s site has a problem right now. Please try again later.';

  @override
  String messageNasaRefused(String status) {
    return 'NASA\'s site refused the request (HTTP $status). Please try again later.';
  }

  @override
  String get messageNasaUnreachable => 'Could not reach NASA\'s site. Check your connection and try again.';

  @override
  String get messageNasaTimeout => 'NASA\'s site took too long to answer. Please try again.';

  @override
  String get messageNasaUnreadable => 'NASA\'s answer could not be read. Please try again later.';

  @override
  String get messageNasaEmpty => 'NASA has no picture of the day right now. Please try again later.';

  @override
  String get messageSavedPictureFailed => 'The saved picture could not be loaded.';

  @override
  String get messageChatUnreachable => 'Could not reach the assistant. Check your connection and try again.';

  @override
  String messageChatUnavailable(String status) {
    return 'The assistant is unavailable right now (HTTP $status). Please try again later.';
  }

  @override
  String get messageChatNoReply => 'The assistant didn\'t send back a reply. Please try again.';

  @override
  String get messageChatVisitorLimit => 'You\'ve reached the chat limit for this hour. Please try again later.';

  @override
  String get messageChatVisitorDailyLimit => 'You\'ve reached the chat limit for today. It resets at 00:00 UTC.';

  @override
  String get messageChatDailyLimit => 'The assistant has reached its free limit for today. It resets at 00:00 UTC.';

  @override
  String get messageChatTooLong => 'The conversation is too long to send.';

  @override
  String get messageChatProblem => 'The assistant is unavailable right now. Please try again later.';

  @override
  String get messageTranslationUnavailable => 'The translation is unavailable right now';

  @override
  String get apodEnglishNote => 'NASA\'s text is available only in English.';

  @override
  String get apodTranslate => 'Translate into Arabic';

  @override
  String get apodTranslating => 'Translating…';

  @override
  String get apodTranslationNote => 'Machine translation, may contain errors';

  @override
  String get apodShowEnglish => 'Show the English text';

  @override
  String get language => 'Language';

  @override
  String get languageFailed => 'The language could not be loaded. Check your connection and try again.';
}

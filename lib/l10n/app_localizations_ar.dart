// ignore_for_file: deprecated_member_use, text_direction_code_point_in_literal, text_direction_code_point_in_comment

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'النظام الشمسي';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get close => 'إغلاق';

  @override
  String get linkFailed => 'تعذر فتح الرابط.';

  @override
  String get solarSystem => 'النظام الشمسي';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get play => 'تشغيل';

  @override
  String get zoomIn => 'تكبير';

  @override
  String get zoomOut => 'تصغير';

  @override
  String get showWholeSystem => 'عرض النظام بأكمله';

  @override
  String get tabPlanet => 'الكوكب';

  @override
  String get tabTimeline => 'الأحداث';

  @override
  String get tabQuiz => 'الاختبار';

  @override
  String get tabToday => 'صورة اليوم';

  @override
  String get tabChat => 'اسأل المساعد';

  @override
  String get quickFacts => 'حقائق سريعة';

  @override
  String get distanceFromSun => 'البعد عن الشمس';

  @override
  String get orbitalPeriod => 'مدة الدوران حول الشمس';

  @override
  String get surfaceTemperature => 'حرارة السطح';

  @override
  String get averageTemperature => 'متوسط الحرارة';

  @override
  String get diameter => 'القطر';

  @override
  String get planetDescription => 'الوصف';

  @override
  String get funFacts => 'حقائق ممتعة';

  @override
  String get learnMoreOnWikipedia => 'اقرأ المزيد في ويكيبيديا';

  @override
  String kilometers(String number) {
    return '$number كم';
  }

  @override
  String millionKilometers(String number) {
    return '$number مليون كم';
  }

  @override
  String billionKilometers(String number) {
    return '$number مليار كم';
  }

  @override
  String degreesCelsius(String number) {
    return '⁦$number°C⁩';
  }

  @override
  String earthDays(num count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$days يوم أرضي',
      many: '$days يومًا أرضيًا',
      few: '$days أيام أرضية',
      two: 'يومان أرضيان',
      one: 'يوم أرضي واحد',
      zero: '$days يوم أرضي',
    );
    return '$_temp0';
  }

  @override
  String get timelineTitle => 'أحداث في تاريخ الفلك';

  @override
  String get typeDiscovery => 'اكتشاف';

  @override
  String get typeMission => 'مهمة';

  @override
  String get typeObservation => 'رصد';

  @override
  String get typeTheory => 'نظرية';

  @override
  String get selectedEvent => 'الحدث المختار:';

  @override
  String eventWithYear(String title, String year) {
    return '$title ($year)';
  }

  @override
  String eventFlyingTo(String title, String year, String planet) {
    return '$title ($year): ننتقل إلى $planet';
  }

  @override
  String get learnMore => 'اقرأ المزيد';

  @override
  String get quizTitle => 'اختبار النظام الشمسي';

  @override
  String get quizProgress => 'التقدم في الاختبار';

  @override
  String questionOf(int number, int total) {
    return 'السؤال $number من $total';
  }

  @override
  String get previous => 'السابق';

  @override
  String get next => 'التالي';

  @override
  String get finish => 'إنهاء';

  @override
  String get correctAnswerLabel => 'الإجابة الصحيحة:';

  @override
  String get yourWrongAnswerLabel => 'إجابتك (خاطئة):';

  @override
  String get correct => 'إجابة صحيحة';

  @override
  String notQuite(String answer) {
    return 'إجابة غير صحيحة. الإجابة هي $answer';
  }

  @override
  String get quizComplete => 'اكتمل الاختبار!';

  @override
  String yourScore(int score, int total) {
    return 'نتيجتك: $score من $total';
  }

  @override
  String bestScore(int score, int total) {
    return 'أفضل نتيجة: $score من $total';
  }

  @override
  String get bestScoreYet => 'هذه أفضل نتيجة لك حتى الآن!';

  @override
  String get scorePerfect => 'نتيجة كاملة! أنت خبير في النظام الشمسي!';

  @override
  String get scoreGood => 'أحسنت! واصل التعلم عن نظامنا الشمسي!';

  @override
  String get scoreLow => 'واصل الاستكشاف والتعلم عن نظامنا الشمسي!';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get reviewAnswers => 'راجع إجاباتك';

  @override
  String get correctLabel => 'صحيح:';

  @override
  String get wrongLabel => 'خطأ:';

  @override
  String yourAnswer(String answer) {
    return 'إجابتك: $answer';
  }

  @override
  String correctAnswer(String answer) {
    return 'الإجابة الصحيحة: $answer';
  }

  @override
  String get apodTitle => 'صورة اليوم الفلكية';

  @override
  String get apodLoading => 'جارٍ تحميل صورة اليوم';

  @override
  String get apodPictureLoading => 'جارٍ تحميل الصورة';

  @override
  String get apodNoPicture => 'لا توجد صورة لعرضها هنا اليوم.';

  @override
  String get apodVideo => 'مادة اليوم مقطع فيديو: شاهده على موقع ناسا.';

  @override
  String apodCredit(String name) {
    return 'المصدر: ⁨$name⁩';
  }

  @override
  String apodCopyright(String name) {
    return 'حقوق النشر: ⁨$name⁩';
  }

  @override
  String get apodPictureFailed => 'تعذر تحميل الصورة.';

  @override
  String apodItShows(String description) {
    return 'تُظهر الصورة: ⁨$description⁩';
  }

  @override
  String get apodSavedNotice => 'هذه صورة محفوظة؛ خدمة ناسا غير متاحة';

  @override
  String get tryingAgain => 'جارٍ إعادة المحاولة…';

  @override
  String get viewOnNasa => 'عرض على موقع ناسا';

  @override
  String get chatTitle => 'اسأل مساعد الفلك';

  @override
  String chatIntro(String planet) {
    return 'اسألني ما تشاء عن $planet أو عن الفضاء عمومًا.';
  }

  @override
  String get chatDisclaimer => 'الإجابات من نموذج ذكاء اصطناعي وقد تكون خاطئة.';

  @override
  String get chatHint => 'اسأل عن الفضاء';

  @override
  String get send => 'إرسال';

  @override
  String chatTooLong(int length, int max) {
    return 'النص طويل جدًا: $length من $max حرف';
  }

  @override
  String chatLength(int length, int max) {
    return '$length من $max';
  }

  @override
  String get chatYou => 'أنت:';

  @override
  String get chatAssistant => 'المساعد:';

  @override
  String get chatTyping => 'المساعد يكتب';

  @override
  String get aboutAndCredits => 'حول التطبيق والمصادر';

  @override
  String get creditsAuthor => 'النظام الشمسي، من تطوير بلال صقر.';

  @override
  String get creditsScale =>
      'الأحجام والمسافات والسرعات ليست بمقياسها الحقيقي: فبالمقياس الحقيقي ستكون معظم الكواكب أصغر من أن تُرى.';

  @override
  String get creditsTextures =>
      'صور الشمس والكواكب والقمر والكويكبات: ⁨Solar System Scope⁩، برخصة ⁨CC BY 4.0⁩، مع تغيير أبعادها. سطح بلوتو وأسطح الكويكبات متخيَّلة.';

  @override
  String get creditsNasa =>
      'صورة اليوم: ناسا، والأشخاص المذكورون مع كل صورة. الصورة التي تظهر عندما تكون خدمة ناسا غير متاحة: «مطاردة ظل القمر»، ناسا.';

  @override
  String get allLicences => 'جميع التراخيص';

  @override
  String get messageNasaBusy => 'تتلقى ناسا طلبات كثيرة جدًا الآن. يُرجى المحاولة مرة أخرى بعد بضع دقائق.';

  @override
  String get messageNasaProblem => 'يواجه موقع ناسا مشكلة الآن. يُرجى المحاولة مرة أخرى لاحقًا.';

  @override
  String messageNasaRefused(String status) {
    return 'رفض موقع ناسا الطلب (⁦HTTP $status⁩). يُرجى المحاولة مرة أخرى لاحقًا.';
  }

  @override
  String get messageNasaUnreachable => 'تعذر الوصول إلى موقع ناسا. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get messageNasaTimeout => 'استغرق موقع ناسا وقتًا طويلًا في الرد. يُرجى المحاولة مرة أخرى.';

  @override
  String get messageNasaUnreadable => 'تعذرت قراءة رد ناسا. يُرجى المحاولة مرة أخرى لاحقًا.';

  @override
  String get messageNasaEmpty => 'ليس لدى ناسا صورة لليوم الآن. يُرجى المحاولة مرة أخرى لاحقًا.';

  @override
  String get messageSavedPictureFailed => 'تعذر تحميل الصورة المحفوظة.';

  @override
  String get messageChatUnreachable => 'تعذر الوصول إلى المساعد. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String messageChatUnavailable(String status) {
    return 'المساعد غير متاح الآن (⁦HTTP $status⁩). يُرجى المحاولة مرة أخرى لاحقًا.';
  }

  @override
  String get messageChatNoReply => 'لم يرسل المساعد ردًا. يُرجى المحاولة مرة أخرى.';

  @override
  String get messageChatVisitorLimit => 'بلغت الحد المسموح به من الرسائل لهذه الساعة. يُرجى المحاولة مرة أخرى لاحقًا.';

  @override
  String get messageChatVisitorDailyLimit =>
      'بلغت الحد المسموح به من الرسائل لهذا اليوم. يتجدد الحد عند الساعة 00:00 بالتوقيت العالمي (UTC).';

  @override
  String get messageChatDailyLimit =>
      'بلغ المساعد حده المجاني لهذا اليوم. يتجدد الحد عند الساعة 00:00 بالتوقيت العالمي (UTC).';

  @override
  String get messageChatTooLong => 'المحادثة أطول من أن تُرسل.';

  @override
  String get messageChatProblem => 'المساعد غير متاح الآن. يُرجى المحاولة مرة أخرى لاحقًا.';

  @override
  String get messageTranslationUnavailable => 'الترجمة غير متاحة الآن';

  @override
  String get apodEnglishNote => 'نص ناسا متاح بالإنجليزية فقط.';

  @override
  String get apodTranslate => 'ترجم إلى العربية';

  @override
  String get apodTranslating => 'جارٍ الترجمة…';

  @override
  String get apodTranslationNote => 'ترجمة آلية وقد تحتوي أخطاء';

  @override
  String get apodShowEnglish => 'عرض النص الإنجليزي';

  @override
  String get language => 'اللغة';

  @override
  String get languageFailed => 'تعذر تحميل اللغة العربية. تحقق من اتصالك وحاول مرة أخرى.';
}

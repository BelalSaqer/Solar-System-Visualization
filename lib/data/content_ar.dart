import '../models/app_content.dart';

// The same facts as in content_en.dart, whose sources are in docs/FACTS.md.
// Change both together. A test compares the numbers.

const AppContent contentAr = AppContent(
  planets: {
    'Mercury': PlanetText(
      name: 'عطارد',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/عطارد',
      description: 'عطارد هو أصغر كواكب النظام الشمسي وأقربها إلى الشمس. يدور حول الشمس في 88 يومًا أرضيًا فقط، مما يجعله أسرع الكواكب.',
      funFacts: [
        'ليس لعطارد أقمار، ويكاد يخلو من الغلاف الجوي',
        'عطارد أقرب الكواكب إلى الشمس، لكن الزهرة أشد حرارة منه',
        'يشبه سطح عطارد تضاريس قمرنا المليئة بالفوهات',
      ],
    ),
    'Venus': PlanetText(
      name: 'الزهرة',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/الزهرة',
      description: 'الزهرة هي الكوكب الثاني من حيث البعد عن الشمس، وأكثر الكواكب اقترابًا من الأرض. وهي أحد الكواكب الصخرية الداخلية الأربعة.',
      funFacts: [
        'تدور الزهرة حول نفسها في اتجاه معاكس لمعظم الكواكب الأخرى',
        'الزهرة هي أشد كواكب النظام الشمسي حرارة',
        'تستغرق الزهرة 243 يومًا أرضيًا لتدور حول نفسها مرة واحدة، وهي مدة أطول من سنتها',
      ],
    ),
    'Earth': PlanetText(
      name: 'الأرض',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/الأرض',
      description: 'الأرض هي الكوكب الثالث من حيث البعد عن الشمس، والمكان الوحيد المعروف بوجود الحياة فيه. تغطي المياه نحو 71% من سطحها.',
      funFacts: [
        'الأرض هي الكوكب الوحيد الذي لا يعود اسمه الإنجليزي إلى الأساطير اليونانية أو الرومانية',
        'حرارة اللب الداخلي للأرض تقارب حرارة سطح الشمس',
        'تمتد الطبقة الخارجية من الغلاف الجوي للأرض إلى نحو 10,000 كيلومتر في الفضاء',
      ],
    ),
    'Mars': PlanetText(
      name: 'المريخ',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/المريخ',
      description: 'المريخ هو الكوكب الرابع من حيث البعد عن الشمس، وكثيرًا ما يُسمى «الكوكب الأحمر» بسبب لونه المائل إلى الحمرة في سماء الليل.',
      funFacts: [
        'يضم المريخ أكبر بركان في النظام الشمسي، وهو جبل أوليمبوس',
        'يعود لونه الأحمر إلى أكسيد الحديد (الصدأ) على سطحه',
        'للمريخ قمران: فوبوس وديموس',
      ],
    ),
    'Jupiter': PlanetText(
      name: 'المشتري',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/المشتري',
      description: 'المشتري هو أكبر كواكب النظام الشمسي. وهو عملاق غازي، وبقعته الحمراء العظيمة عاصفة أكبر من الأرض.',
      funFacts: [
        'يوم المشتري هو الأقصر بين الكواكب، إذ يبلغ نحو 10 ساعات',
        'يتابع الفلكيون البقعة الحمراء العظيمة منذ عام 1831 على الأقل',
        'للمشتري 115 قمرًا معروفًا (حتى عام 2026)',
      ],
    ),
    'Saturn': PlanetText(
      name: 'زحل',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/زحل',
      description: 'زحل هو الكوكب السادس من حيث البعد عن الشمس، ويشتهر بنظام حلقاته البارز المكوّن من عدد لا يُحصى من قطع الجليد والصخور والغبار.',
      funFacts: [
        'تتكون حلقات زحل في معظمها من جليد الماء',
        'لزحل 293 قمرًا معروفًا (حتى عام 2026)، أي أكثر من أي كوكب آخر',
        'زحل هو الكوكب الوحيد الذي تقل كثافته عن كثافة الماء',
      ],
    ),
    'Uranus': PlanetText(
      name: 'أورانوس',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/أورانوس',
      description: 'أورانوس هو الكوكب السابع من حيث البعد عن الشمس. وهو عملاق جليدي، والكوكب الوحيد الذي يدور حول نفسه مائلًا على جانبه.',
      funFacts: [
        'يدور أورانوس والزهرة حول نفسيهما في اتجاه معاكس لبقية الكواكب',
        'له 13 حلقة معروفة',
        'سُمّي الكوكب باسم إله السماء عند اليونانيين',
      ],
    ),
    'Neptune': PlanetText(
      name: 'نبتون',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/نبتون',
      description: 'نبتون هو الكوكب الثامن وأبعد الكواكب عن الشمس. وهو عملاق جليدي، ويساعد الميثان في غلافه الجوي على منحه لونه الأزرق.',
      funFacts: [
        'تهب على نبتون أقوى الرياح في النظام الشمسي',
        'البقعة المظلمة العظيمة، وهي عاصفة بحجم الأرض رُصدت عام 1989، اختفت منذ ذلك الحين',
        'يستغرق نبتون نحو 165 سنة أرضية ليدور حول الشمس',
      ],
    ),
    'Pluto': PlanetText(
      name: 'بلوتو',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/بلوتو',
      description: 'بلوتو كوكب قزم في حزام كايبر. كان يُعد الكوكب التاسع حتى أُعيد تصنيفه على أنه كوكب قزم عام 2006.',
      funFacts: [
        'بلوتو أصغر من قمر الأرض',
        'له خمسة أقمار معروفة، أكبرها شارون',
        'تدوم السنة على بلوتو نحو 248 سنة أرضية',
      ],
    ),
  },
  questions: {
    'redPlanet': 'أي كوكب يُعرف بالكوكب الأحمر؟',
    'largest': 'ما أكبر كوكب في نظامنا الشمسي؟',
    'closest': 'أي كوكب هو الأقرب إلى الشمس؟',
    'mostMoons': 'أي كوكب له أكبر عدد من الأقمار؟',
    'brightestRings': 'أي كوكب له أكبر الحلقات وأكثرها سطوعًا؟',
    'hottest': 'ما أشد الكواكب حرارة في نظامنا الشمسي؟',
    'onItsSide': 'أي كوكب يدور حول نفسه مائلًا على جانبه؟',
    'clockwise': 'أي هذه الكواكب يدور حول نفسه باتجاه عقارب الساعة عند النظر إليه من فوق القطب الشمالي للشمس؟',
    'greatRedSpot': 'على أي كوكب توجد البقعة الحمراء العظيمة؟',
    'earthsTwin': 'أي كوكب يُسمى توأم الأرض لأن حجمه قريب من حجمها؟',
  },
  events: {
    'heliocentrism': EventText(
      title: 'نظرية مركزية الشمس',
      description: 'نشر نيكولاس كوبرنيكوس نظريته عن مركزية الشمس، التي تضع الشمس في مركز الكون.',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/مركزية_الشمس',
    ),
    'galileo': EventText(
      title: 'أرصاد غاليليو',
      description: 'اكتشف غاليليو غاليلي أكبر أربعة أقمار للمشتري باستخدام تلسكوبه.',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/غاليليو_غاليلي',
    ),
    'newton': EventText(
      title: 'قوانين نيوتن',
      description: 'نشر إسحاق نيوتن كتابه «المبادئ»، الذي شرح فيه الجاذبية الكونية وقوانين الحركة.',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/قوانين_نيوتن_للحركة',
    ),
    'uranus': EventText(
      title: 'اكتشاف أورانوس',
      description: 'اكتشف ويليام هيرشل أورانوس، وهو أول كوكب يُكتشف باستخدام التلسكوب.',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/وليم_هرشل',
    ),
    'neptune': EventText(
      title: 'اكتشاف نبتون',
      description: 'عثر يوهان غاله على نبتون قرب الموضع الذي توقعته حسابات أوربان لوفيرييه.',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/اكتشاف_نبتون',
    ),
    'sputnik': EventText(
      title: 'سبوتنيك 1',
      description: 'أطلق الاتحاد السوفييتي أول قمر صناعي إلى مدار حول الأرض.',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/سبوتنك_1',
    ),
    'gagarin': EventText(
      title: 'أول إنسان في الفضاء',
      description: 'أصبح يوري غاغارين أول إنسان يدور حول الأرض.',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/فوستوك_1',
    ),
    'moonLanding': EventText(
      title: 'الهبوط على القمر',
      description: 'أنزلت أبولو 11 البشر على القمر لأول مرة.',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/أبولو_11',
    ),
    'voyager': EventText(
      title: 'مهمتا فوياجر',
      description: 'أُطلقت فوياجر 1 وفوياجر 2. وأصبحتا لاحقًا أول جسمين من صنع الإنسان يصلان إلى الفضاء بين النجمي.',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/برنامج_فوياجر',
    ),
    'hubble': EventText(
      title: 'إطلاق هابل',
      description: 'أُطلق تلسكوب هابل الفضائي. وهو يرى تفاصيل أدق بكثير مما تراه التلسكوبات الموجودة تحت الغلاف الجوي.',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/مقراب_هابل_الفضائي',
    ),
    'plutoReclassified': EventText(
      title: 'إعادة تصنيف بلوتو',
      description: 'أعاد الاتحاد الفلكي الدولي تصنيف بلوتو على أنه كوكب قزم.',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/تعريف_الاتحاد_الفلكي_الدولي_للكوكب',
    ),
    'plutoFlyby': EventText(
      title: 'التحليق بالقرب من بلوتو',
      description: 'أصبحت نيو هورايزونز التابعة لناسا أول مركبة فضائية تحلق بالقرب من بلوتو.',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/نيو_هورايزونز',
    ),
    'blackHole': EventText(
      title: 'أول صورة لثقب أسود',
      description: 'نشر فريق تلسكوب أفق الحدث أول صورة لثقب أسود، وقد رُصد عام 2017.',
      wikipediaUrl: 'https://ar.wikipedia.org/wiki/مقراب_أفق_الحدث',
    ),
  },
  missions: {'Voyager 1': 'فوياجر 1', 'New Horizons': 'نيو هورايزونز'},
);

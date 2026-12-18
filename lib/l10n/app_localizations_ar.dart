// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'كلام طفلي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get language => 'اللغة';

  @override
  String get appearance => 'المظهر';

  @override
  String get system => 'النظام';

  @override
  String get light => 'فاتح';

  @override
  String get dark => 'داكن';

  @override
  String get privacy => 'خصوصية التطبيق';

  @override
  String get terms => 'الشروط وإخلاء المسؤولية';

  @override
  String get developer => 'من RoidNet';

  @override
  String get fullTerms => 'افتح شروط RoidNet في المتصفح';

  @override
  String get portfolioPrivacy => 'افتح سياسة RoidNet العامة في المتصفح';

  @override
  String get cannotOpen => 'تعذر فتح الرابط.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get done => 'تم';

  @override
  String get next => 'التالي';

  @override
  String get back => 'رجوع';

  @override
  String get save => 'حفظ';

  @override
  String get close => 'إغلاق';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get delete => 'إزالة';

  @override
  String get ourApps => 'تطبيقاتنا الأخرى';

  @override
  String get contact => 'تواصل معنا';

  @override
  String get whatsappCta => 'راسلنا على واتساب';

  @override
  String version(String v) {
    return 'الإصدار $v';
  }

  @override
  String get welcomeTitle => 'ساعد طفلك على أول كلماته';

  @override
  String welcomeBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'و$count نشاط',
      many: 'و$count نشاطاً',
      few: 'و$count أنشطة',
      two: 'ونشاطان',
      one: 'ونشاط واحد',
      zero: 'ولا نشاط',
    );
    return 'مدرّب لغة وكلام للوالدين. مراحل بحسب العمر، $_temp0 كلها باللعب ولا تحتاج أدوات خاصة، وسجل لكل كلمة جديدة.';
  }

  @override
  String get childNameLabel => 'اسم طفلك';

  @override
  String get childNameHint => 'مثال: آدم';

  @override
  String get birthLabel => 'تاريخ الميلاد';

  @override
  String get birthHint => 'يُستخدم لاختيار المرحلة العمرية';

  @override
  String get bilingualLabel => 'لغتان في البيت';

  @override
  String get bilingualHint => 'يضيف أنشطة ونصائح للغتين';

  @override
  String get startButton => 'ابدأ';

  @override
  String get skipForNow => 'ليس الآن';

  @override
  String homeEyebrow(String name) {
    return 'اليوم مع ⁦$name⁩';
  }

  @override
  String get homeTitle => 'العبوا معاً';

  @override
  String get homeIntro => 'اختر نشاطاً قصيراً.';

  @override
  String get planEmpty => 'لا توجد أنشطة لهذه المرحلة بعد.';

  @override
  String get planDone => 'أنجزت الثلاثة اليوم. عد غداً.';

  @override
  String activityMinutes(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دقيقة',
      few: '$n دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get goalListening => 'الإنصات';

  @override
  String get goalUnderstanding => 'الفهم';

  @override
  String get goalFirstwords => 'أول الكلمات';

  @override
  String get goalSounds => 'أصوات الكلام';

  @override
  String get goalPhrases => 'الجمل';

  @override
  String get goalConversation => 'الحوار';

  @override
  String get goalBilingual => 'لغتان';

  @override
  String get markDone => 'أنهيت النشاط';

  @override
  String get doneToday => 'أُنجز اليوم';

  @override
  String wordsLogged(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n كلمة مسجّلة',
      few: '$n كلمات مسجّلة',
      two: 'كلمتان مسجّلتان',
      one: 'كلمة واحدة مسجّلة',
    );
    return '$_temp0';
  }

  @override
  String get wordOfDay => 'كلمة اليوم';

  @override
  String get addWord => 'أضف كلمة';

  @override
  String get wordHint => 'ماذا قال طفلك؟';

  @override
  String get wordListTitle => 'كلمات طفلك';

  @override
  String get wordEmpty => 'لا كلمات بعد. أضف الأولى عندما تسمعها.';

  @override
  String wordCount(num n, num limit) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n كلمة من $limit مجاناً',
      few: '$n كلمات من $limit مجاناً',
      two: 'كلمتان من $limit مجاناً',
      one: 'كلمة واحدة من $limit مجاناً',
    );
    return '$_temp0';
  }

  @override
  String get suggestedTitle => 'الكلمات التي يتعلمها الأطفال أولاً';

  @override
  String get addSuggested => 'أضف';

  @override
  String get catPeople => 'الناس';

  @override
  String get catFood => 'الطعام والشراب';

  @override
  String get catAnimals => 'الحيوانات';

  @override
  String get catBody => 'الجسم';

  @override
  String get catToys => 'الألعاب';

  @override
  String get catHome => 'البيت';

  @override
  String get catActions => 'كلمات الفعل';

  @override
  String get catDescribing => 'الصفات';

  @override
  String get catOutside => 'الخارج';

  @override
  String get catNumbers => 'الأرقام';

  @override
  String get catColors => 'الألوان';

  @override
  String get milestonesTitle => 'مهارات النطق واللغة';

  @override
  String get milestonesIntro =>
      'حدِّد ما يفعله طفلك بالفعل. كل طفل مختلف، وتأخر مهارة ليس تشخيصاً.';

  @override
  String milestonesProgress(String done, String total) {
    return '$done من $total مهارة محدَّدة';
  }

  @override
  String get redFlagsCta => 'متى تسأل مختصاً';

  @override
  String get redFlagsTitle => 'تحدث مع مختص إذا';

  @override
  String get redFlagsIntro =>
      'هذه العلامات تستحق مراجعة أخصائي نطق ولغة أو طبيب طفلك. السؤال المبكر لا يضر أبداً.';

  @override
  String get redFlagsFooter =>
      'هذا التطبيق دليل للوالدين لا أداة طبية. التقييم الحقيقي يقوم به مختص مؤهل فقط.';

  @override
  String get activitiesTitle => 'الأنشطة';

  @override
  String get activitiesIntro =>
      'لعب يومي مبني على ما تفعله أصلاً. صفِّ حسب العمر أو حسب المهارة التي تريد تنميتها.';

  @override
  String get filterAge => 'العمر';

  @override
  String get filterGoal => 'الهدف';

  @override
  String get allAges => 'كل الأعمار';

  @override
  String get allGoals => 'الكل';

  @override
  String get activityWhy => 'لماذا يفيد';

  @override
  String get activitySteps => 'كيف تفعله';

  @override
  String get activityTip => 'نصيحة واحدة';

  @override
  String activityDoneLabel(String date) {
    return 'أنجزت هذا في $date';
  }

  @override
  String get lockedTitle => 'أنشطة أخرى مقفلة';

  @override
  String lockedBody(num open, num total, num locked) {
    return 'المفتوح $open من $total نشاطًا، والمقفل $locked.';
  }

  @override
  String get unlockPro => 'افتح برو';

  @override
  String get watchAd => 'شاهد إعلانًا وافتح 10 أنشطة إضافية';

  @override
  String get adLoading => 'جارٍ تحميل الإعلان';

  @override
  String get adFailed => 'الإعلان غير جاهز. حاول بعد دقيقة.';

  @override
  String get rewardedDismissed => 'أُغلق الإعلان قبل انتهائه.';

  @override
  String get rewardedConfirmTitle => 'تشاهد إعلاناً قصيراً؟';

  @override
  String get rewardedConfirmBody =>
      'تُفتح 10 أنشطة مقفلة إضافية على هذا الجهاز وتبقى مفتوحة.';

  @override
  String get watchNow => 'شاهد';

  @override
  String get proLockedNote =>
      'الخطة المجانية: جزء من كل مرحلة عمرية، وكل المهارات، و30 كلمة. شاهد إعلانًا قصيرًا لفتح 10 أنشطة إضافية.';

  @override
  String get band0_6 => '0 إلى 6 أشهر';

  @override
  String get band6_12 => '6 إلى 12 شهراً';

  @override
  String get band12_18 => '12 إلى 18 شهراً';

  @override
  String get band18_24 => '18 إلى 24 شهراً';

  @override
  String get band2_3 => 'سنتان إلى 3 سنوات';

  @override
  String get band3_4 => '3 إلى 4 سنوات';

  @override
  String msMonthsBand(int from, num to) {
    String _temp0 = intl.Intl.pluralLogic(
      to,
      locale: localeName,
      other: '$to شهر',
      many: '$to شهراً',
      few: '$to أشهر',
    );
    return '$from إلى $_temp0';
  }

  @override
  String progressStreak(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'يوم',
      many: 'يوماً متتالياً',
      few: 'أيام متتالية',
      two: 'يومان',
      one: 'يوم',
      zero: 'يوم',
    );
    return '$_temp0';
  }

  @override
  String progressWords(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'كلمة',
      many: 'كلمة مسجلة',
      few: 'كلمات مسجلة',
      two: 'كلمتان',
      one: 'كلمة',
      zero: 'كلمة',
    );
    return '$_temp0';
  }

  @override
  String progressActivities(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'نشاط',
      many: 'نشاطاً منجزاً',
      few: 'أنشطة منجزة',
      two: 'نشاطان',
      one: 'نشاط',
      zero: 'نشاط',
    );
    return '$_temp0';
  }

  @override
  String get recentWords => 'أحدث الكلمات';

  @override
  String get childProfile => 'ملف الطفل';

  @override
  String get childName => 'الاسم';

  @override
  String get childAge => 'العمر';

  @override
  String get editChild => 'تعديل';

  @override
  String ageMonths(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n شهراً',
      few: '$n أشهر',
      two: 'شهران',
      one: 'شهر واحد',
    );
    return '$_temp0';
  }

  @override
  String ageYears(num y, num m) {
    String _temp0 = intl.Intl.pluralLogic(
      y,
      locale: localeName,
      other: '$y سنة',
      few: '$y سنوات',
      two: 'سنتان',
      one: 'سنة واحدة',
    );
    String _temp1 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$m شهراً',
      few: '$m أشهر',
      two: 'شهران',
      one: 'شهر واحد',
    );
    return '$_temp0 و$_temp1';
  }

  @override
  String get reminderTitle => 'تذكير يومي';

  @override
  String get reminderBody => 'تنبيه قصير لفعل نشاط واحد مع طفلك.';

  @override
  String reminderOn(String time) {
    return 'التذكير مفعّل عند $time';
  }

  @override
  String get reminderOff => 'التذكير متوقف';

  @override
  String get reminderDenied =>
      'الإشعارات مغلقة لهذا التطبيق في إعدادات النظام.';

  @override
  String get proTitle => 'برو';

  @override
  String get proBody => 'المكتبة الكاملة وكلمات بلا حد.';

  @override
  String get restore => 'استعادة المشتريات';

  @override
  String get restoreDone => 'تمت استعادة المشتريات.';

  @override
  String get restoreNone => 'لا شيء للاستعادة في هذا الحساب.';

  @override
  String get purchaseUnavailable => 'المتجر غير متاح الآن.';

  @override
  String get planWeekly => 'أسبوعي';

  @override
  String get planMonthly => 'شهري';

  @override
  String get planYearly => 'سنوي';

  @override
  String get planYearlyDiscount => 'سنوي بسعر خاص';

  @override
  String get planLifetime => 'مدى الحياة';

  @override
  String get planLifetimeDiscount => 'مدى الحياة بسعر خاص';

  @override
  String get planPerWeek => 'في الأسبوع';

  @override
  String get planPerMonth => 'في الشهر';

  @override
  String get planPerYear => 'في السنة';

  @override
  String get planOnce => 'مرة واحدة';

  @override
  String benefitLibrary(int count) {
    return 'كل الأنشطة ($count) ولكل الأعمار';
  }

  @override
  String get benefitWords => 'كلمات بلا حد';

  @override
  String get benefitAds => 'إزالة كل الإعلانات';

  @override
  String get benefitDevices => 'الاستعادة على أجهزتك الأخرى';

  @override
  String get termsNote =>
      'تتجدد الاشتراكات تلقائياً حتى الإلغاء. يمكنك الإدارة أو الإلغاء من حساب المتجر.';

  @override
  String get homeTab => 'اليوم';

  @override
  String get activitiesTab => 'الأنشطة';

  @override
  String get milestonesTab => 'المهارات';

  @override
  String get wordsTab => 'الكلمات';

  @override
  String get dayTipTitle => 'نصيحة اليوم';

  @override
  String get dayTipBody =>
      'احكِ ما تفعله بجمل قصيرة. طفلك يحتاج أن يسمع الكلمات أثناء حدوث الفعل.';

  @override
  String get addWordCta => 'سجّلها';

  @override
  String get wordSaved => 'تم الحفظ.';

  @override
  String get wordDuplicate => 'هذه الكلمة موجودة بالفعل.';

  @override
  String get emptyWord => 'اكتب الكلمة أولاً.';

  @override
  String get weekReport => 'هذا الأسبوع';

  @override
  String wordsThisWeek(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n كلمة جديدة هذا الأسبوع',
      few: '$n كلمات جديدة هذا الأسبوع',
      two: 'كلمتان جديدتان هذا الأسبوع',
      one: 'كلمة جديدة واحدة هذا الأسبوع',
    );
    return '$_temp0';
  }

  @override
  String streakDays(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوماً متتابعاً',
      few: '$n أيام متتابعة',
      two: 'يومان متتابعان',
      one: 'يوم واحد متتابع',
    );
    return '$_temp0';
  }

  @override
  String get activityOfDay => 'مقترح الآن';

  @override
  String get redFlagsHeader => 'يستحق مراجعة';

  @override
  String get medicalNote => 'ليس استشارة طبية';

  @override
  String get noResults => 'لا شيء يطابق هذا التصفية.';

  @override
  String get searchHint => 'ابحث في الأنشطة';

  @override
  String get settingsTab => 'الإعدادات';

  @override
  String get proActive => 'برو مفعّل';

  @override
  String get wordsAll => 'كل الكلمات';

  @override
  String get progressTitle => 'التقدم';

  @override
  String activitiesDone(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n نشاطاً منجزاً',
      few: '$n أنشطة منجزة',
      two: 'نشاطان منجزان',
      one: 'نشاط واحد منجز',
    );
    return '$_temp0';
  }

  @override
  String get firstYearNote =>
      'تاريخ الميلاد يُستخدم فقط لاختيار المرحلة العمرية ويبقى على هذا الجهاز.';

  @override
  String get rateApp => 'قيّم التطبيق';

  @override
  String get adLabel => 'إعلان';

  @override
  String get continueFree => 'تابع بالخطة المجانية';

  @override
  String get discountTitle => 'شيء أخير';

  @override
  String get discountBody =>
      'هذا سعر خاص أقل. الاشتراك يتجدد بالسعر العادي ما لم تُلغِه. ومدى الحياة دفعة واحدة ولا يتجدد أبدًا.';

  @override
  String get planAutoRenew => 'يتجدد تلقائياً';

  @override
  String get planOneTime => 'دفعة واحدة';

  @override
  String get proBilling =>
      'الدفع يتم عبر حساب المتجر. يمكنك الإلغاء في أي وقت من إعدادات المتجر.';

  @override
  String get proBuy => 'متابعة';

  @override
  String get proError => 'لم تكتمل عملية الشراء. حاول بعد قليل.';

  @override
  String get restorePurchases => 'استعادة المشتريات';

  @override
  String get rewardedFailed => 'لم يكتمل الإعلان ولم يُفتح شيء.';

  @override
  String get privacyBody =>
      'كل شيء في هذا التطبيق يبقى على هاتفك. اسم الطفل وتاريخ ميلاده والأنشطة التي تُعلّمها والمهارات والكلمات المسجلة تُخزَّن في مساحة التطبيق على هذا الجهاز. لا يوجد نظام حسابات ولا نستلم هذه البيانات.\n\nيعرض التطبيق إعلانات عبر Google AdMob، وهي إعلانات غير مخصصة: التطبيق لا يتتبعك ولا يطلب إذن التتبع، ولا تستلم AdMob إلا ما تحتاجه لعرض إعلان غير مخصص وقياسه وفق سياسة خصوصية Google. شراء برو يزيل كل الإعلانات. التطبيق لا يطلب موقعك ولا جهات اتصالك ولا الكاميرا ولا الميكروفون.\n\nإذا راسلتنا نرى رسالتك فقط. حذف التطبيق يحذف كل ما خزّنه على الجهاز.';

  @override
  String get termsBody =>
      'هذا التطبيق دليل للوالدين ومقدمي الرعاية، وليس جهازاً طبياً ولا يشخّص أي حالة. المهارات إرشاد عام: الأطفال يتطورون بسرعات مختلفة، والتقييم الحقيقي يقوم به مختص مؤهل فقط.\n\nالأنشطة اقتراحات للعب اليومي، وتبقى مسؤولاً عن مراقبة طفلك وعن سلامة الأشياء المستخدمة وعن اختيار ما يناسب طفلك.\n\nيُباع برو عبر Google Play أو App Store. الاشتراكات تتجدد تلقائياً حتى الإلغاء، ويمكنك الإلغاء من حساب المتجر. الأسعار تظهر في المتجر قبل الدفع. لا شيء في هذا التطبيق وعد بنتيجة معينة.';

  @override
  String get watchAdUnlock => 'شاهد إعلانًا لفتح 10 أنشطة إضافية';

  @override
  String get startActivity => 'ابدأ النشاط';

  @override
  String get nextStep => 'الخطوة التالية';

  @override
  String get todayPlanTitle => 'خطة اليوم';

  @override
  String planProgress(Object done, Object total) {
    return '$done من $total منجزة';
  }

  @override
  String get wordsTitle => 'كلمات طفلك';

  @override
  String wordsDaysAgo(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'قبل $n يوم',
      many: 'قبل $n يوماً',
      few: 'قبل $n أيام',
      one: 'أمس',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String get wdSun => 'أحد';

  @override
  String get wdMon => 'اثنين';

  @override
  String get wdTue => 'ثلاثاء';

  @override
  String get wdWed => 'أربعاء';

  @override
  String get wdThu => 'خميس';

  @override
  String get wdFri => 'جمعة';

  @override
  String get wdSat => 'سبت';

  @override
  String get milestonesSource => 'منقولة بتصرف من قوائم فحص CDC لعام 2022';

  @override
  String get upgradeTitle => 'ترقية';

  @override
  String freeCountLine(num open, num total, num locked) {
    return 'المفتوح $open من $total · المقفل $locked';
  }

  @override
  String get rewardedWordsConfirmBody =>
      'يمكنك تسجيل 10 كلمات إضافية على هذا الجهاز وتبقى متاحة.';

  @override
  String get wordLimitTitle => 'قائمة الكلمات ممتلئة';

  @override
  String wordLimitBody(num limit) {
    return 'الخطة المجانية تحفظ $limit كلمة. اشترك في برو لكلمات بلا حد، أو شاهد إعلانًا قصيرًا لإضافة 10 كلمات.';
  }

  @override
  String get editWord => 'تعديل';

  @override
  String get deleteWord => 'حذف';

  @override
  String get editWordTitle => 'تعديل الكلمة';

  @override
  String get deleteWordTitle => 'حذف هذه الكلمة؟';

  @override
  String deleteWordBody(String word) {
    return 'ستُحذف «$word» من القائمة.';
  }

  @override
  String get wordsHint =>
      'يمكنك تعديل أي كلمة أو حذفها من زري «تعديل» و«حذف» تحتها.';

  @override
  String get gotIt => 'فهمت';

  @override
  String get privacyOptions => 'خيارات خصوصية الإعلانات';

  @override
  String get privacyOptionsHint => 'غيّر اختياراتك لموافقة الإعلانات';

  @override
  String get emailCta => 'راسلنا بالبريد';

  @override
  String weeklyGoal(int done, int goal) {
    return 'هذا الأسبوع: $done من $goal كلمات جديدة';
  }

  @override
  String get qaTitle => 'أسئلة الأهل';

  @override
  String get qaIntro => 'إجابات قصيرة عن أكثر ما يسأله الأهل.';

  @override
  String get reportTitle => 'تقرير الشهر';

  @override
  String get shareReport => 'شاركوا التقرير مع العائلة أو الطبيب';

  @override
  String get hearWord => 'اسمعوا الكلمة';
}
